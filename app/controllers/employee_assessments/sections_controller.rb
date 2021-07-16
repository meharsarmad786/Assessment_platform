# Responsible for handling survey sections within Employee Assessments.
class EmployeeAssessments::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_employee!, :find_employee_assessment_and_submission!,
    :ensure_assessment_launched!

  def show
    @organisation = @submission.assessment.organisation

    # Fetch all the employee assessment sections, and for each one determine
    # whether the current employee has completed the section. This is so that
    # we can display the section navigation and show the user which sections
    # have already been completed.
    @sections = Section.from(<<~SQL.squish
      (
        SELECT sections.*, SUM(CASE WHEN answers.* IS NULL THEN 1 END) is NULL as is_complete
        FROM sections
        LEFT JOIN questions ON sections.id = questions.section_id
        LEFT JOIN answers ON answers.question_id = questions.id AND answers.submission_id = #{@submission.id}
        WHERE sections.survey_id = #{@submission.assessment.employee_survey.id}
        GROUP BY sections.id
        ORDER BY sections.number
      ) sections
    SQL
    )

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
              submission_id = #{@submission.id}
          )
      END as likert_value,
      CASE
        WHEN questions.response_type = #{Question.response_types['likert_na']} THEN
          (
            SELECT
              chosen_option
            FROM answers
            JOIN likert_na_values ON answers.answer_value_id = likert_na_values.id
            WHERE
              question_id = questions.id AND
              submission_id = #{@submission.id}
          )
      END as likert_na_value,
      CASE
        WHEN questions.response_type = #{Question.response_types['tick']} THEN
          (
            SELECT
              tick_values.options
            FROM answers
            JOIN tick_values ON answers.answer_value_id = tick_values.id
            WHERE
              question_id = questions.id AND
              submission_id = #{@submission.id}
          )
      END AS tick_value,
      (
        SELECT
          comment
        FROM answers
        WHERE
          question_id = questions.id AND
          submission_id = #{@submission.id}
      ) AS comment,
      EXISTS (
        SELECT 1
        FROM questions q
        WHERE q.parent_question_id = questions.id
      )
      AS has_child_question
    SQL
  end

  private

  def find_employee_assessment_and_submission!
    @employee_assessment = current_employee.employee_assessments.find params[:employee_assessment_id]
    @submission = @employee_assessment.submission
  end

  def ensure_assessment_launched!
    unless @submission.assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end
end
