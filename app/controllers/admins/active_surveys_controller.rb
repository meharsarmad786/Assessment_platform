# All new assessments should be created with the Active Survey
# Surveys can only be set to active when not marked as draft
class Admins::ActiveSurveysController < Admins::BaseController
  before_action :authenticate_admin!, :authenticate_with_otp!, :set_active_surveys

  layout "admins"

  # GET /admins/active_surveys
  # Index contains a form with the active surveys pre-selected in dropdowns
  # and all non-draft surveys are available as options.
  # The form posts to admins/active_surveys#update_all.
  def index
    available_surveys = Survey.where(draft: false)
    @business_representative_surveys = available_surveys.business.representative
    @business_employee_surveys = available_surveys.business.employee
    @education_representative_surveys = available_surveys.school.representative
    @education_employee_surveys = available_surveys.school.employee
  end

  # PATCH/PUT /admins/active_surveys/update_all
  # Update all 4 active surveys.
  def update_all
    active_surveys = [@active_business_representative, @active_business_employee, @active_education_representative, @active_education_employee]
    @active_business_representative.survey_id = active_survey_params[:active_business_representative]
    @active_business_employee.survey_id = active_survey_params[:active_business_employee]
    @active_education_representative.survey_id = active_survey_params[:active_education_representative]
    @active_education_employee.survey_id = active_survey_params[:active_education_employee]

    if active_surveys.any?(&:invalid?)
      flash[:alert] = 'Oops, something went wrong. Please try again'
    else
      active_surveys.each { |active_survey| active_survey.save }
      flash[:notice] = 'Updated active surveys'
    end

    return redirect_to admins_active_surveys_path
  end

  private

    # Find the 4 active surveys or initialize them.
    def set_active_surveys
      active_surveys = ActiveSurvey.all
      @active_business_representative = ActiveSurvey.find_or_initialize_by(organisation_type: :business, respondent_type: :representative)
      @active_business_employee = ActiveSurvey.find_or_initialize_by(organisation_type: :business, respondent_type: :employee)
      @active_education_representative = ActiveSurvey.find_or_initialize_by(organisation_type: :school, respondent_type: :representative)
      @active_education_employee = ActiveSurvey.find_or_initialize_by(organisation_type: :school, respondent_type: :employee)
    end

    # Only allow a list of trusted parameters through.
    def active_survey_params
      params.permit(
        :active_business_representative,
        :active_business_employee,
        :active_education_representative,
        :active_education_employee,
      )
    end
end
