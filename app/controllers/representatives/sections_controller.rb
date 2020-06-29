class Representatives::SectionsController < ApplicationController
  layout 'assessments'

  def show
    @self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    @total_sections = Section.where(survey: :representative).count
    @section = Section.find_by(survey: :representative, number: params[:number])
    @questions = @section.questions.select <<~SQL.squish
      id, title,
      (
        SELECT
          answer_value
        FROM answers
        WHERE
          question_id = questions.id AND
          submission_id = #{@self_assessment.submission.id}
      ) AS answer_value
    SQL
  end
end
