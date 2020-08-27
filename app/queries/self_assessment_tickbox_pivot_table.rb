# Similar API to TickboxPivotTable (so that the views can be shared) but
# for self-assessments, not employee assessments. Therefore it acts upon
# the direct answers, not aggregated answers.
class SelfAssessmentTickboxPivotTable

  def initialize(self_assessments, assessment)
    @self_assessments = self_assessments
    @assessment = assessment
    process!
  end

  def percentage_for(option, question)
    # We accept partial results for reps, so we might not have a value for
    # this question if no one answered it. That's pretty unlikely, but it
    # does come up in one of our tests.
    @results[[question.id, option]] || 0
  end

  private

  def process!
    # Unwrap the JSONB representing answers, then turn them into percentages
    query = <<~SQL.squish
    WITH
      option_answers AS (
        SELECT
          question_id,
          (jsonb_each(options)).key AS option,
          (jsonb_each(options)).value::int AS value

        FROM tick_values
        JOIN answers ON answers.answer_value_id = tick_values.id
        JOIN submissions ON answers.submission_id = submissions.id
        /* requires .select(:id) to force .to_sql to return a table with self_assessments.id */
        JOIN (#{@self_assessments.select(:id).to_sql}) self_assessments ON submissions.result_id = self_assessments.id
        WHERE answers.answer_value_type = 'TickValue'
          AND submissions.result_type = 'SelfAssessment'
          AND assessment_id = #{@assessment.id}
      )

    SELECT
      question_id,
      option,
      (1.0*sum(value)/count(*))::float AS percentage
    FROM option_answers
    GROUP BY question_id, option
    SQL

    results = ActiveRecord::Base.connection.exec_query query

    # Hash it up
    @results = results.each_with_object({}) do |row, acc|
      acc[[row['question_id'], row['option']]] = row['percentage']
    end
  end
end
