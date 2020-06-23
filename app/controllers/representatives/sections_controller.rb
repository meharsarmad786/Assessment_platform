class Representatives::SectionsController < ApplicationController

  def show
    @self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    @total_sections = Section.where(survey: :representative).count
    @section = Section.find_by(survey: :representative, number: params[:number])
    @questions = @section.questions.map do |question|
      {
        id: question.id,
        title: question.title,
        answer_value: question.answers.find_by(self_assessment: @self_assessment)&.answer_value
      }
    end
  end
end
