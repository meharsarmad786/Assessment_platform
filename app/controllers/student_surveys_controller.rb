# Responsible for handling the Student Surveys.
class StudentSurveysController < ApplicationController
  before_action :load_demographics, only: [:edit, :update]
  before_action :find_student_survey, only: [:edit, :update]
  before_action :find_organisation, :find_assessment
  before_action :ensure_student_survey_launched!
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
    # Assign so we don't lose progress
    @student_survey.attributes = student_survey_params

    unless fields_all_present?
      flash.now[:alert] = 'Please complete all the questions'
      render :edit
      return
    end

    ActiveRecord::Base.transaction do
      @student_survey.update!(student_survey_params)

      # Mark the submission as submitted
      @student_survey.submission.update!(submitted_at: Time.now)
    end

    # TODO: this will need a touch
    redirect_to thank_you_student_path

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, "Error submitting Student Survey #{@student_survey.id}"
    flash.now[:alert] = 'Oops! Something went wrong submitting your assessment. Please try again.'
    render :edit
  end

  private

  # TODO: might want to refactor!
  def find_organisation
    @organisation = if @student_survey
      @student_survey.submission.assessment.organisation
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
    @demographics = StudentSurvey.all_demographics_with_choices
  end

  def student_survey_params
    params.require(:student_survey).permit(StudentSurvey.all_demographics)
  end

  def fields_all_present?
    fields = StudentSurvey.all_demographics
    fields.all? { |param| student_survey_params[param].present? }
  end
end
