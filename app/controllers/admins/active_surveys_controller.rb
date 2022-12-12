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
    @representative_surveys = available_surveys.school.representative
    @employee_surveys = available_surveys.school.employee
  end

  # PATCH/PUT /admins/active_surveys/update_all
  # Update all 2 active surveys.
  def update_all
    active_surveys = [@active_representative, @active_employee]
    @active_representative.survey_id = active_survey_params[:active_education_representative]
    @active_employee.survey_id = active_survey_params[:active_education_employee]

    if active_surveys.any?(&:invalid?)
      flash[:alert] = 'Oops, something went wrong. Please try again'
    else
      active_surveys.each { |active_survey| active_survey.save }
      flash[:notice] = 'Updated active surveys'
    end

    return redirect_to admins_active_surveys_path
  end

  private

    # Find the 2 active surveys or initialize them.
    def set_active_surveys
      active_surveys = ActiveSurvey.all
      @active_representative = ActiveSurvey.find_or_initialize_by(organisation_type: :school, respondent_type: :representative)
      @active_employee = ActiveSurvey.find_or_initialize_by(organisation_type: :school, respondent_type: :employee)
    end

    # Only allow a list of trusted parameters through.
    def active_survey_params
      params.permit(
        :active_education_representative,
        :active_education_employee,
      )
    end
end
