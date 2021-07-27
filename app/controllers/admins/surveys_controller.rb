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
    @survey = Survey.new

    unless valid_organisation_type?(survey_params[:organisation_type]) && valid_respondent_type?(survey_params[:respondent_type])
      flash.now[:alert] = 'Please select a valid organisation and survey type.'
      render :new
      return
    end

    @survey = Survey.new(survey_params)

    if @survey.save
      flash[:notice] = 'Survey was successfully created.'
      redirect_to edit_admins_survey_path(@survey)
    else
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :new
    end
  end

  def edit
    @survey = Survey.find(params[:id])
  end

  def update
    @survey = Survey.find(params[:id])

    @survey.draft = false if params[:commit] == 'Publish'

    if @survey.update(survey_params)
      flash[:notice] = 'Survey was successfully updated.'
      survey_redirect_path = if params[:commit] == 'Publish'
        admins_surveys_path
      else
        edit_admins_survey_path(@survey)
      end

      redirect_to survey_redirect_path
    else
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :edit
    end
  end

  private

  def survey_params
    params.require(:survey).permit(:name, :organisation_type, :respondent_type)
  end

  def valid_organisation_type?(organisation_type)
    Survey.organisation_types.include?(organisation_type)
  end

  def valid_respondent_type?(respondent_type)
    Survey.respondent_types.include?(respondent_type)
  end
end
