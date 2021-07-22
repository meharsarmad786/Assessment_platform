class Admins::SurveysController < Admins::BaseController
  before_action :authenticate_admin!
  before_action :authenticate_with_otp!

  layout "admins"

  # GET admin/surveys or admin/surveys.json
  def index
    # ToDo show which ones are the ActiveSurveys - branch not merged yet
    @surveys = Survey.all.order(created_at: :desc)
  end

  def new
    @survey = Survey.new
  end

  def create
    @survey = Survey.new(survey_params)

    @survey.draft = false if params[:commit] == 'Publish'

    if @survey.save
      survey_redirect_path = if params[:commit] == 'Publish'
        admins_surveys_path
      else
        # link to edit
      end

      redirect_to survey_redirect_path
    else
      render :new
    end
  end

  private

  def survey_params
    params.require(:survey).permit(:name, :organisation_type, :respondent_type)
  end
end
