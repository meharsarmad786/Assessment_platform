# Responsible for handling survey sections within Employee Assessments.
class StaffSurveys::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_employee!, :find_staff_survey_and_submission!,
    :ensure_assessment_launched!

  def show
    @organisation = @submission.assessment.organisation

    # Fetch all the employee assessment sections.
    @sections = Section.where(survey: @submission.assessment.employee_survey).order(:number)

    @current_section = @sections.find_by!(number: params[:number])

    # Depending on the question type, the user's saved answer will either be
    # under likert_value or tick_value. Use the right one when rendering the
    # results.
    @questions = @current_section
      .questions
      .where(parent_question_id: nil)
      .order(number: :asc)
      .select <<~SQL.squish
        questions.*,
        CASE
          WHEN questions.response_type = #{Question.response_types["likert"]} THEN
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
          WHEN questions.response_type = #{Question.response_types["likert_na"]} THEN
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
          WHEN questions.response_type = #{Question.response_types["tick"]} THEN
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

  def find_staff_survey_and_submission!
    @staff_survey = current_employee.staff_surveys.find params[:staff_survey_id]
    @submission = @staff_survey.submission
  end

  def ensure_assessment_launched!
    unless @submission.assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end
end
