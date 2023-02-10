class Admins::SurveysController < Admins::BaseController
  before_action :set_survey, only: [:show, :edit, :update]
  before_action :set_survey_editor, only: [:show, :edit]
  before_action :validate_survey!, only: :update

  # GET admin/surveys or admin/surveys.json
  def index
    @surveys = Survey.all.order(created_at: :desc)
  end

  def new
    @survey = Survey.new
  end

  def create
    # We used to support v1 and v2 demographics for the 'employee' respondent_type.
    # Now all staff surveys are created with v2 demographics.
    # Default the demographic version to v2 for employees
    # Other respondent types don't need a demographics_version.
    #
    # TODO: remove the demographics_version column when it's safe to do & if it's always going to be v2
    demographics_version = survey_params[:respondent_type] == 'employee' ? 'v2' : nil

    @survey = Survey.new(survey_params.merge(demographics_version: demographics_version))

    if @survey.save
      flash[:notice] = 'Survey was successfully created.'
      redirect_to admins_survey_path(@survey)
    else
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :new
    end
  end

  def edit
  end

  def update
    @survey.draft = false if params[:commit] == 'Publish'

    if @survey.update(survey_params)
      flash[:notice] = 'Survey was successfully updated.'

      redirect_to admins_survey_path(@survey)
    else
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :edit
    end
  end

  def show
    @sections = @survey
      .sections
      .includes(questions: :child_questions)
      .order(number: :asc)
  end

  private

  def survey_params
    params.require(:survey).permit(:name, :respondent_type)
  end

  def set_survey
    @survey ||= Survey.find(params[:id])
  end

  def set_survey_editor
    @survey_editor ||= SurveyEditor.new(@survey)
  end

  def validate_survey!
    if params[:commit] == 'Publish' && @survey.sections.none? # TODO: this will need changing to be questions
      redirect_to edit_admins_survey_path(@survey), flash: { alert: 'Please add sections and questions to the survey before it is published.' }
    end
  end
end
