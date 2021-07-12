class Admins::ActiveSurveysController < Admins::BaseController
  before_action :authenticate_admin!
  before_action :authenticate_with_otp!

  # GET /active_surveys
  def index
    @active_surveys = ActiveSurvey.all
  end

  # PATCH/PUT /active_surveys/1
  def update
    if @active_survey.update(active_survey_params)
      redirect_to @active_survey, notice: "Active survey was successfully updated."
    else
      render :index, status: :unprocessable_entity
    end
  end

  private

    # Only allow a list of trusted parameters through.
    def active_survey_params
      params.require(:active_survey).permit(:survey_id)
    end
end
