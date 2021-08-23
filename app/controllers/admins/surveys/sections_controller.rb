class Admins::Surveys::SectionsController < Admins::BaseController
  before_action :load_survey

  layout "admins"

  def new
    @section = @survey.sections.new
  end

  def create
    @section = @survey.sections.new(section_params)

    if @section.save
      flash[:notice] = 'Section was successfully created.'
      redirect_to admins_survey_path(@survey)
    else
      p params
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :new
    end
  end

  def edit
    @section = Section.find(params[:id])
  end

  def update
    @section = Section.find(params[:id])

    if @section.update(section_params)
      flash[:notice] = 'Section was successfully updated.'
      redirect_to admins_survey_path(@survey)
    else
      flash.now[:alert] = 'Oops, something went wrong. Please try again.'
      render :edit
    end
  end

  def destroy
    @section = Section.find params[:id]

    if @section.destroy
      flash[:notice] = "Section deleted"
    else
      flash[:alert] = "Oops, something went wrong. Please try again"
    end
    redirect_to admins_survey_path(@survey)
  end

  private

  def section_params
    params.require(:section).permit(:title, :lead, :number, :duration, :survey_id)
  end

  def load_survey
    @survey = Survey.find(params[:survey_id])
  end
end
