class Admins::Surveys::SectionsController < Admins::BaseController
  before_action :authenticate_admin!
  before_action :authenticate_with_otp!
  before_action :load_survey

  layout "admins"

  def new
    @section = Section.new
  end

  def create
    @section = @survey.sections.new(section_params)

    if @section.save
      flash[:notice] = 'Section was successfully created.'
      # that's where admins will be able to add questions
      redirect_to admins_survey_path(@survey)
    else
      p params
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :new
    end
  end

  private

  def section_params
    params.require(:section).permit(:title, :lead, :number, :duration, :survey_id)
  end

  def load_survey
    @survey = Survey.find(params[:survey_id])
  end
end