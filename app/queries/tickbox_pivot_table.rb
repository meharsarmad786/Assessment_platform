# Represents a set of tickbox questions with the same options as an
# addressable pivot table for displaying in the report.
class TickboxPivotTable

  def initialize(aggregated_answers)
    @aggregated_answers = aggregated_answers
    process!
  end

  def percentage_for(option, question)
    @results[[question.id, option]]
  end

  private

  def process!
    query = <<~SQL.squish
      WITH
        percentages AS (
          SELECT
            question_id,
            (jsonb_each(answer_value_chosen_option)).key AS option,
            (jsonb_each(answer_value_chosen_option)).value,
            num_of_responses
          FROM
            (
              #{@aggregated_answers.to_sql}
            ) aggregated_answers
        )
      SELECT
        question_id,
        option,
        sum((value::float * num_of_responses)) / sum(num_of_responses) AS percentage
      FROM
        percentages
      GROUP BY
        question_id, option
    SQL

    results = ActiveRecord::Base.connection.exec_query query

    @results = results.each_with_object({}) do |row, acc|
      acc[[row['question_id'], row['option']]] = row['percentage']
    end
  end

end
