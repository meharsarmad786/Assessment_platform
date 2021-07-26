class ImportantQuestions
  # TODO: Maybe pull this elsewhere when we add new demographics, especially
  # as it's needed elsewhere
  ALL_DEMOGRAPHICS = %w(gender religion sex ethnic_group sexuality parental_status disability).freeze
  THRESHOLD = 30

  # Wrapper around result row
  class Result
    def initialize(row)
      @row = row
    end

    def question_id
      @row['question_id']
    end
  end

  attr_reader :results

  def initialize(assessment)
    @assessment = assessment
    @results = results!
  end

  def count_for_section(section)
    questions.where(section: section).count
  end

  # Not the fastest.
  def include?(question)
    questions.find_by(id: question.id)
  end

  def questions
    @questions ||= Question.where(id: results.map(&:question_id).uniq)
  end

  def flagged_demographics_for(question)
    results.select{|result| result.question_id == question.id}
  end
  
  private

  # Collect together all instances of a question where > x% of single
  # demographics (e.g. 'male', not 'male, muslim') with more than x respondents
  # responded negatively. Obviously this only applies to likert questions.
  #
  # Do this by counting up all the negative answers, and non-negative answers
  # and use PSQL `GROUPING SETS` to make all the permutations.
  #
  # (if you want to do combo demographics, make it one big GROUPING SET
  # instead)
  def results!
    sql = <<~SQL.squish
      WITH
        negative_answers AS (
          SELECT
            question_id,
            #{ALL_DEMOGRAPHICS.join(', ')},
            SUM(num_of_responses) AS negative

          FROM aggregated_answers
            INNER JOIN questions q ON aggregated_answers.question_id = q.id
          WHERE assessment_id = #{@assessment.id}
            AND q.response_type IN (0, 3)
            AND CASE
                  WHEN q.reverse_score IS FALSE THEN
                    answer_value_chosen_option IN ('0'::jsonb, '1'::jsonb)
                  ELSE
                    answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
            END
            AND #{excluded_demographics}
          GROUP BY question_id, #{grouping_sets_clause}
        ),

        not_negative_answers AS (
          SELECT
            question_id,
            #{ALL_DEMOGRAPHICS.join(', ')},
            SUM(num_of_responses) AS not_negative

          FROM aggregated_answers
            INNER JOIN questions q ON aggregated_answers.question_id = q.id
          WHERE assessment_id = #{@assessment.id}
            AND q.response_type IN (0, 3)
            AND CASE
                  WHEN q.reverse_score IS FALSE THEN
                    answer_value_chosen_option NOT IN ('0'::jsonb, '1'::jsonb)
                  ELSE
                    answer_value_chosen_option NOT IN ('3'::jsonb, '4'::jsonb)
            END
            AND #{excluded_demographics}
          GROUP BY question_id, #{grouping_sets_clause}
        ),

        question_answers AS (
          SELECT
            n.*,
            p.not_negative,
            n.negative + p.not_negative                               AS total,
            100 * (n.negative::float / (n.negative + p.not_negative)) AS percent_negative
          FROM negative_answers n
            JOIN not_negative_answers p ON
              n.question_id = p.question_id AND
              /* Coalesce NULL so we can join on it; NULL != NULL */
              #{coalesce_join_clause}
        )
      SELECT *
      FROM question_answers
        JOIN questions ON questions.id = question_answers.question_id
      WHERE total > #{Rails.configuration.minimum_granularity}
        AND percent_negative > #{THRESHOLD}
      ORDER BY percent_negative DESC
    SQL

    ActiveRecord::Base.connection.exec_query(sql).map{|r| Result.new(r)}
  end


  private

  # We join negative & non-negative answers together based on the question
  # & all the demographic answers. However you can't join NULL to NULL because
  # SQL considers NULL != NULL. So we COALESCE them to a suitable value. This
  # generates that big JOIN clause, 'cos it's ugly to write out by hand.
  def coalesce_join_clause
    ALL_DEMOGRAPHICS.map{|d| coalesce_join_phrase(d)}.join(' AND ')
  end

  def coalesce_join_phrase(demographic)
    "COALESCE(n.#{demographic}, -1) = COALESCE(p.#{demographic}, -1)"
  end

  # Generate the GROUPING SETS clause
  def grouping_sets_clause
    "GROUPING SETS (#{ALL_DEMOGRAPHICS.map{|d| "(#{d})" }.join(',')})".freeze
  end

  # Snippet of SQL that refers to the demographics we don't want to group
  # up e.g. 'prefer not to say'.
  def excluded_demographics
    <<~SQL.squish.freeze
      gender != 5
      AND sex != 2
      AND sexuality != 2
      AND religion != 6
      AND parental_status != 4
      AND disability != 2
      AND belief_in_equal_opportunities != 2
      AND ethnic_group != 18
    SQL
  end

end
