# Represents a set of tickbox questions with the same options as an
# addressable pivot table for displaying in the report.
#
# Feed it an ActiveRecord::Relation of AggregatedAnswer. They should only
# be AggregatedAnswer for tick questions, otherwise it'll break as it tries
# to unpeel the non-existent JSONB objects.
#
# It runs a single SQL query and then converts the results into a lookup
# hash keyed by question ID & option text.
class TickboxPivotTable

  def initialize(aggregated_answers)
    @aggregated_answers = aggregated_answers
    process!
  end

  # Get the percentage (between 0 and 1) of people that ticked this option
  # for that question.
  def percentage_for(option, question)
    @results[[question.id, option]]
  end

  private

  # The need for this makes me wonder about the architecture of our
  # AggregatedAnswer, again.
  def process!
    # This query:
    #
    # 1. Unwraps the aggregated JSONB values into individual rows, then
    #    calculates a new percentage for the entire set across all filtered
    #    demographics.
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

    # Hash it up!
    @results = results.each_with_object({}) do |row, acc|
      acc[[row['question_id'], row['option']]] = row['percentage']
    end
  end

end
