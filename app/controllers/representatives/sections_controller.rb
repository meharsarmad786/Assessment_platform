class Representatives::SectionsController < ApplicationController
  before_action :authenticate_user!
  layout 'assessments'

  def show
    @self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    @organisation_type = @self_assessment.submission.assessment.organisation_type

    # Fetch all the self assessment sections, and for each one determine
    # whether the current user has completed the section. This is so that
    # we can display the section navigation and show the user which sections
    # have already been completed.
    survey_ids = @self_assessment.submission.assessment.surveys.pluck(:id)
    @sections = Section.from(<<~SQL.squish
      (
        SELECT sections.*, SUM(CASE WHEN answers.* IS NULL THEN 1 END) is NULL as is_complete
        FROM sections
        JOIN surveys ON sections.survey_id = surveys.id
        LEFT JOIN questions ON sections.id = questions.section_id
        LEFT JOIN answers ON answers.question_id = questions.id AND answers.submission_id = #{@self_assessment.submission.id}
        WHERE surveys.id IN (#{survey_ids.join(', ')}) AND surveys.respondent_type = 1 AND surveys.organisation_type = #{Survey.organisation_types[@organisation_type]}
        GROUP BY sections.id
        ORDER BY sections.number
      ) sections
    SQL
    )

    @current_section = @sections.find_by!(number: params[:number])

    @questions = @current_section.questions.select <<~SQL.squish
      questions.*,
      CASE
        WHEN questions.response_type = #{Question.response_types['progress']} THEN
          (
            SELECT
              chosen_option
            FROM answers
            JOIN progress_values ON answers.answer_value_id = progress_values.id
            WHERE
              question_id = questions.id AND
              submission_id = #{@self_assessment.submission.id}
          )
      END as progress_value,
      CASE
        WHEN questions.response_type = #{Question.response_types['tick']} THEN
          (
            SELECT
              tick_values.options
            FROM answers
            JOIN tick_values ON answers.answer_value_id = tick_values.id
            WHERE
              question_id = questions.id AND
              submission_id = #{@self_assessment.submission.id}
          )
      END AS tick_value
    SQL
  end
end
