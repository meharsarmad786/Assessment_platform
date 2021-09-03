class DemographicsData

  def self.for(assessment: assessment, question: question)
    return [] unless AggregatedAnswer.where(assessment: assessment, question: question).present?

    query = <<-SQL.squish
      WITH
        absolute_values AS (
          SELECT SUM(num_of_responses) FILTER (WHERE CASE
            WHEN q.reverse_score IS FALSE
              THEN answer_value_chosen_option IN ('0'::jsonb, '1'::jsonb)
            ELSE answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
          END) AS negative,
            SUM(num_of_responses) FILTER (WHERE answer_value_chosen_option = '2'::jsonb) AS neutral,
            SUM(num_of_responses) FILTER (WHERE CASE
                WHEN q.reverse_score IS FALSE
                  THEN answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
                ELSE answer_value_chosen_option IN ('1'::jsonb, '2'::jsonb)
              END) AS positive,
              SUM(num_of_responses) FILTER (WHERE answer_value_chosen_option = '5'::jsonb) AS na,
            SUM(num_of_responses) AS total,
            gender,
            religion,
            sex,
            ethnic_group,
            sexuality,
            parental_status,
            disability,
            belief_in_equal_opportunities,
            additional_needs,
            disability_declared,
            identifies_disability_as,
            age,
            single_parent,
            pregnancy,
            socio_economic_status
          FROM
            aggregated_answers
            JOIN questions q ON aggregated_answers.question_id = q.id
          WHERE
            question_id = question.id
            AND assessment_id = assessment.id
          GROUP BY
            GROUPING SETS (
            (gender), (religion), (sex), (ethnic_group), (sexuality), (parental_status), (disability),
            (belief_in_equal_opportunities), (additional_needs), (disability_declared),
            (identifies_disability_as), (age), (single_parent), (pregnancy), (socio_economic_status))
        )
      SELECT *, 1.0 * negative / total AS percent_negative
      FROM
        absolute_values
      ORDER BY
        percent_negative DESC
      SQL

      ActiveRecord::Base.connection.exec_query(query)
  end
end
