# Responsible for handling survey sections within Employee Assessments.
class StudentSurveys::SectionsController < ApplicationController
  layout 'assessments'

  # TODO: add before actions
  before_action :find_student_survey_and_submission!
  before_action :ensure_student_survey_launched!

  def show
    # TODO: check whether we need this? I can't find it used anywhere...
    @organisation = @submission.assessment.organisation

    # Fetch all the student survey sections.
    @sections = Section.where(survey: @submission.assessment.student_survey).order(:number)

    @current_section = @sections.find_by!(number: params[:number])

    # Depending on the question type, the user's saved answer will either be
    # under likert_value or tick_value. Use the right one when rendering the
    # results.
    @questions = @current_section.questions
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

  def find_student_survey_and_submission!
    @student_survey = StudentSurvey.find params[:student_survey_id]
    @submission = @student_survey.submission
  end

  def ensure_student_survey_launched!
    assessment = @submission.assessment

    unless assessment.student_surveys_launched?
      redirect_to root_path, alert: 'Sorry, this assessment is currently unavailable.'
    end
  end
end
