class Representatives::SectionsController < ApplicationController

  def show
    @self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    @total_sections = Section.where(survey: :representative).count
    @section = Section.find_by(survey: :representative, number: params[:id])
    @questions = @section.questions
  end

end
