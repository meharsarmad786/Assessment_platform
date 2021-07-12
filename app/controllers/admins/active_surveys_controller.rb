class Admins::ActiveSurveysController < Admins::BaseController
  before_action :authenticate_admin!
  before_action :authenticate_with_otp!
  before_action :set_active_surveys

  layout "admins"

  # GET /active_surveys
  def index
    # All non-draft surveys are available to set to active
    available_surveys = Survey.where(draft: false)
    @business_representative_surveys = available_surveys.business.representative
    @business_employee_surveys = available_surveys.business.employee
    @education_representative_surveys = available_surveys.school.representative
    @education_employee_surveys = available_surveys.school.employee
  end

  #
  def update_all
    ActiveRecord::Base.transaction do
      @active_business_representative.survey_id = active_survey_params[:active_business_representative]
      @active_business_employee.survey_id = active_survey_params[:active_business_employee]
      @active_education_representative.survey_id = active_survey_params[:active_education_representative]
      @active_education_employee.survey_id = active_survey_params[:active_education_employee]

      @active_business_representative.save
      @active_business_employee.save
      @active_education_representative.save
      @active_education_employee.save
    end
    return redirect_to admins_active_surveys_path
  end

  private
    def set_active_surveys
      active_surveys = ActiveSurvey.all
      @active_business_representative = ActiveSurvey.find_or_initialize_by(organisation_type: 'business', respondent_type: 'representative')
      @active_business_employee = ActiveSurvey.find_or_initialize_by(organisation_type: 'business', respondent_type: 'employee')
      @active_education_representative = ActiveSurvey.find_or_initialize_by(organisation_type: 'school', respondent_type: 'representative')
      @active_education_employee = ActiveSurvey.find_or_initialize_by(organisation_type: 'school', respondent_type: 'employee')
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
