# Responsible for handling the Employee Assessments, which are created when an
# employee signs up. Once they've completed the assessment, they are asked to
# provide some demographic details and the assessment is then decoupled from the
# employee to safeguard their anonymity.
class StaffSurveysController < ApplicationController
  before_action :authenticate_employee!, :find_assessment_and_organisation, :find_first_section
  before_action :find_staff_survey, :load_demographics, only: [:edit, :update]
  before_action :find_departments, :find_locations, except: [:edit, :update]

  # Landing page for employees that have just clicked their magic link.
  def landing_page; end

  # Only employees who must give their location and/or department will see this
  # page.
  def new
    @staff_survey = current_employee.staff_surveys.new

    # 🌈
    render layout: 'rainbow'
  end

  # Create a submission and kick the employee off into the survey.
  # If the assessment has locations & departments, they'll have picked one
  # of those, too.
  def create
    # If the employee has already submitted an assessment,
    if current_employee.has_submitted_for?(@organisation.current_assessment)
      redirect_to root_url, alert: 'An assessment has already been submitted for that email address.'
      return
    end

    staff_assessment = current_employee.staff_surveys.create!

    if params[:location_id].present?
      location = @locations.find params[:location_id]
    end

    if params[:department_id].present?
      department = @departments.find params[:department_id]
    end

    Submission.create! do |s|
      s.result = staff_assessment
      s.location = location
      s.department = department
      s.assessment = @assessment
    end

    redirect_to staff_survey_section_path(staff_assessment, @section.number)
  end

  def edit; end

  # Updates the employee assessment with the employee's demographic details, as
  # as well as marking the submission as submitted.
  def update
    # Assign so we don't lose progress
    @staff_survey.attributes = staff_survey_params

    unless all_required_fields_present?
      flash.now[:alert] = 'Please complete all the questions'
      render :edit
      return
    end

    ActiveRecord::Base.transaction do
      @staff_survey.update!(staff_survey_params)

      # Mark the submission as submitted
      @staff_survey.submission.update!(submitted_at: Time.now)
    end

    redirect_to thank_you_path

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, "Error submitting employee assessment #{@staff_survey.id}"
    flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
    render :edit
  end

  private

  def staff_survey_params
    # Include all demographic enum fields plus JSON multi-select fields
    permitted_keys = StaffSurvey.all_demographics.keys + [
      :mental_health_conditions,
      :neurodiversity_conditions,
      :disability_conditions,
      :lived_care_types,
      :caring_responsibilities,
      :languages_spoken,
      :nationality,
      :sex_not_listed_text
    ]
    
    # Permit the fields and also permit arrays for JSON fields
    permitted_params = params.require(:staff_survey).permit(permitted_keys)
    
    # Handle JSON array fields specifically
    json_fields = [:mental_health_conditions, :neurodiversity_conditions, :disability_conditions, :lived_care_types, :caring_responsibilities, :languages_spoken]
    json_fields.each do |field|
      if params[:staff_survey][field].present?
        permitted_params[field] = params[:staff_survey][field]
      end
    end
    
    permitted_params
  end

  def all_required_fields_present?
    StaffSurvey.demographics_required.keys.all? { |param| staff_survey_params[param].present? }
  end

  def find_staff_survey
    @staff_survey = current_employee.staff_surveys.find params[:id]
  end

  def find_assessment_and_organisation
    @organisation = current_employee.organisation
    @assessment = @organisation.current_assessment

    raise ActiveRecord::RecordNotFound unless @assessment

    # The assessment must be in the correct state.
    unless @assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end

  def find_locations
    @locations = @assessment.locations
  end

  def find_departments
    @departments = @assessment.departments
  end

  def find_first_section
    # Find the earliest section
    @section = Section.employee.where(survey: @assessment.employee_survey)
      .order(number: :asc)
      .first

    unless @section
      redirect_to root_url, alert: 'Sorry, you cannot complete an assessment at this time'
    end
  end

  def load_demographics
    @demographics = StaffSurvey.all_demographics
    @nationalities = load_nationalities
  end

  def load_nationalities
    # Load nationality data from the database
    Nationality.for_select
  end
end
