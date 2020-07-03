class Representatives::SectionsController < ApplicationController
  before_action :authenticate_user!
  layout 'assessments'

  def show
    @self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    @total_sections = Section.representative.count
    @section = Section.representative.find_by!(number: params[:number])
    @questions = @section.questions.select <<~SQL.squish
      id, title,
      (
        SELECT
          chosen_option
        FROM answers
        JOIN progress_values ON answers.answer_value_id = progress_values.id
        WHERE
          question_id = questions.id AND
          submission_id = #{@self_assessment.submission.id}
      ) AS answer_value
    SQL
  end
end
