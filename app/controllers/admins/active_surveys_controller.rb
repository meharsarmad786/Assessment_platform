# All new assessments should be created with the Active Survey
# Surveys can only be set to active when not marked as draft
class Admins::ActiveSurveysController < Admins::BaseController
  before_action :set_active_surveys

  # GET /admins/active_surveys
  # Index contains a form with the active surveys pre-selected in dropdowns
  # and all non-draft surveys are available as options.
  # The form posts to admins/active_surveys#update_all.
  def index
    available_surveys = Survey.where(draft: false)
    @representative_surveys = available_surveys.representative
    @employee_surveys = available_surveys.employee
    @student_surveys = available_surveys.student
  end

  # PATCH/PUT /admins/active_surveys/update_all
  # Update all active surveys.
  def update_all
    # set the selected survey from params as the active survey for the correct types
    @active_representative.survey_id = active_survey_params[:active_representative]
    @active_employee.survey_id = active_survey_params[:active_employee]
    @active_student.survey_id = active_survey_params[:active_student]

    # validate and save all
    active_surveys = [@active_representative, @active_employee, @active_student]
    if active_surveys.any?(&:invalid?)
      flash[:alert] = 'Oops, something went wrong. Please try again'
    else
      active_surveys.each(&:save)
      flash[:notice] = 'Updated active surveys'
    end

    redirect_to admins_active_surveys_path
  end

  private

  # Find or initialize the active surveys.
  def set_active_surveys
    @active_representative = ActiveSurvey.find_or_initialize_by(respondent_type: :representative)
    @active_employee = ActiveSurvey.find_or_initialize_by(respondent_type: :employee)
    @active_student = ActiveSurvey.find_or_initialize_by(respondent_type: :student)
  end

  # Only allow a list of trusted parameters through.
  def active_survey_params
    params.permit(
      :active_representative,
      :active_employee,
      :active_student
    )
  end
end
