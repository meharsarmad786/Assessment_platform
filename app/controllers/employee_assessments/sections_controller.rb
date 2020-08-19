# Responsible for handling survey sections within Employee Assessments.
class EmployeeAssessments::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_employee!

  def show
    @employee_assessment = current_employee.employee_assessments.find params[:employee_assessment_id]
    @organisation_type = @employee_assessment.submission.assessment.organisation.organisation_type

    submission = @employee_assessment.submission

    # Fetch all the employee assessment sections, and for each one determine
    # whether the current employee has completed the section. This is so that
    # we can display the section navigation and show the user which sections
    # have already been completed.
    @sections = Section.from(<<~SQL.squish
      (
        SELECT sections.*, SUM(CASE WHEN answers.* IS NULL THEN 1 END) is NULL as is_complete
        FROM sections
        LEFT JOIN questions ON sections.id = questions.section_id
        LEFT JOIN answers ON answers.question_id = questions.id AND answers.submission_id = #{submission.id}
        WHERE sections.survey = 0 AND sections.organisation_type = #{Section.organisation_types[@organisation_type]}
        GROUP BY sections.id
        ORDER BY sections.number
      ) sections
    SQL
    )

    @current_section = Section.employee.find_by!(number: params[:number])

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
