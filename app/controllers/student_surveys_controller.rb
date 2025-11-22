# Responsible for handling the Student Surveys.
class StudentSurveysController < ApplicationController
  before_action :load_demographics, :find_student_survey, only: [:edit, :update]
  before_action :find_organisation, :find_assessment, :ensure_student_survey_launched!
  before_action :find_first_section, only: [:create]
  before_action :find_location, except: [:edit, :update]

  # Landing page for students that have just clicked the url shared
  # with them by their teacher - generated on the owner/champion's dashboard
  # when launching the student survey.
  #
  # GET organisation_student_surveys_start_url
  def new; end

  # Creates a student, student survey & submission (with location if present).
  # Redirects to a section that belongs to a student survey
  # from the organisation's assessment (nested in a newly created StudentSurvey)
  def create
    student = Student.create!(organisation: @organisation)

    student_survey = student.student_surveys.create!

    Submission.create! do |s|
      s.result = student_survey
      s.location = @location
      s.assessment = @assessment
    end

    redirect_to student_survey_section_path(student_survey, @section.number)
  end

  def edit; end

  def update
    begin
      # Assign so we don't lose progress
      @student_survey.attributes = student_survey_params

      unless fields_all_present?
        flash.now[:alert] = 'Please complete all the questions'
        render :edit
        return
      end

      ActiveRecord::Base.transaction do
        # Try to update demographics - this might fail
        @student_survey.update!(student_survey_params)

        # Sync ethnic_group_json to ethnic_group for backward compatibility
        if @student_survey.ethnic_group_json.present? && @student_survey.ethnic_group_json.any?
          # Convert first selected option back to integer for backward compatibility
          first_option = @student_survey.ethnic_group_json.first
          ethnic_group_mapping = {
            'arab' => 0,
            'asian_or_asian_british' => 1,
            'black_african_caribbean_or_black_british' => 2,
            'indigenous' => 3,
            'gypsy_roma_traveller' => 4,
            'jewish' => 5,
            'mixed_other' => 6,
            'white_any' => 7,
            'other_other' => 8,
            'prefer_not_to_say' => 9
          }
          # Only update if the mapping exists - prevent nil assignment
          if ethnic_group_mapping.key?(first_option)
            @student_survey.update_column(:ethnic_group, ethnic_group_mapping[first_option])
          end
        end

        # Mark the submission as submitted - use update_column to bypass validations
        @student_survey.submission.update_column(:submitted_at, Time.now)
      end

      redirect_to thank_you_student_path

    rescue ActionController::ParameterMissing => e
      # Handle missing params - this can happen when student_survey_params is called
      Rollbar.error e,
        "Error submitting Student Survey - ParameterMissing",
        student_survey_id: @student_survey&.id,
        params_keys: params.keys,
        error_message: e.message
      flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
      render :edit

    rescue ActiveRecord::RecordNotFound => e
      # Handle missing records (from before_actions or elsewhere)
      Rollbar.error e,
        "Error submitting Student Survey - RecordNotFound",
        student_survey_id: @student_survey&.id,
        params_id: params[:id],
        error_message: e.message
      flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
      render :edit

    rescue ActiveRecord::RecordInvalid => e
      # Log the validation errors for debugging
      # Don't call student_survey_params here as it might have been the cause of the error
      Rollbar.error e, 
        "Error submitting Student Survey #{@student_survey&.id} - Validation failed",
        student_survey_id: @student_survey&.id,
        errors: @student_survey&.errors&.full_messages,
        params_keys: params[:student_survey]&.keys,
        params_present: params[:student_survey]&.select { |k, v| v.present? } rescue {}
      flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
      render :edit

    rescue NoMethodError => e
      # Handle missing submission or other method errors
      Rollbar.error e, 
        "Error submitting Student Survey #{@student_survey&.id} - NoMethodError",
        student_survey_id: @student_survey&.id,
        submission_present: @student_survey&.submission&.present?,
        error_message: e.message,
        backtrace: e.backtrace&.first(10)
      flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
      render :edit

    rescue StandardError => e
      # Catch-all for any other errors
      Rollbar.error e, 
        "Error submitting Student Survey #{@student_survey&.id} - Unexpected error",
        student_survey_id: @student_survey&.id,
        error_class: e.class.name,
        error_message: e.message,
        backtrace: e.backtrace&.first(10),
        params_keys: params.keys rescue []
      flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
      render :edit
    end
  end

  private

  def find_organisation
    @organisation = if @student_survey
      @student_survey.organisation
    else
      Organisation.find(params[:organisation_id])
    end
  end

  def find_assessment
    @assessment = @organisation.current_assessment
  end

  def ensure_student_survey_launched!
    unless @assessment.student_surveys_launched?
      redirect_to root_path, alert: 'Sorry, this assessment is currently unavailable.'
    end
  end

  def find_location
    @location = @assessment.locations.find_by(id: params[:location_id])
  end

  def find_first_section
    # Find the earliest section
    @section = Section.student.where(survey: @assessment.student_survey)
      .order(number: :asc)
      .first

    unless @section.present?
      redirect_to root_url, alert: 'Sorry, you cannot complete an assessment at this time'
    end
  end

  def find_student_survey
    @student_survey = StudentSurvey.find(params[:id])
  end

  def load_demographics
    @demographics = StudentSurvey.all_demographics
    @nationalities = load_nationalities
  end

  def load_nationalities
    # Load nationality data from the database
    Nationality.for_select
  end



  def fields_all_present?
    # Only check required fields, not optional ones
    required_fields = StudentSurvey.demographics_required.keys
    required_fields.all? { |param| student_survey_params[param].present? }
  end

  def student_survey_params
    # Include all demographic enum fields plus JSON multi-select fields
    # Remove :ethnic_group here because the form now posts it as an array; we'll
    # explicitly permit it as an array below and map it to ethnic_group_json.
    permitted_keys = (StudentSurvey.all_demographics.keys - [:ethnic_group]) + [
      :sex_not_listed_text,
      :pronouns_other_text,
      :ethnic_group_other_text,
      :caring_responsibilities_other_text,
      :nationality
    ]
    
    # Also permit old field names that might still be in the form
    permitted_keys += [
      :neurodiversity_experience,
      :identifies_disability_as
    ]
    
    # Permit all fields including arrays in a single call
    permitted = params.require(:student_survey).permit(
      permitted_keys,
      mental_health_conditions: [],
      disability_conditions: [],
      neurodiversity_conditions: [],
      lived_care_types: [],
      caring_responsibilities: [],
      languages_spoken: [],
      ethnic_group_json: [],
      # Accept the multi-select ethnic_group checkboxes from the form
      ethnic_group: []
    )

    # Map ethnic_group[] (from the checkboxes) to ethnic_group_json for storage
    if permitted.key?(:ethnic_group) && permitted[:ethnic_group].present?
      permitted[:ethnic_group_json] = permitted.delete(:ethnic_group)
    else
      # Ensure we do not attempt to assign an empty array to the integer column
      permitted.delete(:ethnic_group)
    end

    permitted
  end
end