# Responsible for handling survey sections within Employee Assessments.
class EmployeeAssessments::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_employee!

  def show
    @employee_assessment = current_employee.employee_assessments.find params[:employee_assessment_id]
    @sections = Section.employee

    @current_section = @sections.find_by!(number: params[:number])

    # Depending on the question type, the user's saved answer will either be
    # under likert_value or tick_value. Use the right one when rendering the
    # results.
    @questions = @current_section.questions.select <<~SQL.squish
      questions.*,
      CASE
        WHEN questions.response_type = #{Question.response_types['likert']} THEN
          (
            SELECT
              chosen_option
            FROM answers
            JOIN likert_values ON answers.answer_value_id = likert_values.id
            WHERE
              question_id = questions.id AND
              submission_id = #{@employee_assessment.submission.id}
          )
      END as likert_value,
      CASE
        WHEN questions.response_type = #{Question.response_types['tick']} THEN
          (
            SELECT
              tick_values.options
            FROM answers
            JOIN tick_values ON answers.answer_value_id = tick_values.id
            WHERE
              question_id = questions.id AND
              submission_id = #{@employee_assessment.submission.id}
          )        
      END AS tick_value,
      (
        SELECT
          comment
        FROM answers
        WHERE
          question_id = questions.id AND
          submission_id = #{@employee_assessment.submission.id}
      ) AS comment
    SQL
  end
end