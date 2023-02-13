# Calculates and returns questions that have been flagged because they are
# important and because at least one demographic scored > x% negative for
# that question (or the question overall was > x% negative).
class ImportantQuestions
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

  attr_reader :demographic_results, :overall_results

  def initialize(assessment, demographics, aggregated_answers_scope:)
    @assessment = assessment
    @demographics = demographics
    @aggregated_answers_scope = aggregated_answers_scope
    @demographic_results = demographic_results!
    @overall_results = overall_results!
  end

  # Get the count of questions flagged in a section. Returns a number.
  def count_for_section(section)
    questions.where(section: section).count
  end

  # Get all the questions that are flagged, returns an ActiveRecord relation
  def questions
    ids = overall_results.map(&:question_id)
      .concat(demographic_results.map(&:question_id))
      .uniq

    @questions ||= Question.where id: ids
  end

  # Boolean check if a question is flagged.
  def includes?(question)
    demographic_results.any? { |result| result.question_id == question.id } ||
      overall_results.any? { |result| result.question_id == question.id }
  end

  private

  def respondent_type
    scope = @aggregated_answers_scope.to_s
    if scope == 'staff'
      'employee'
    else
      scope
    end
  end

  def respondent_type_num
    Survey.respondent_types[respondent_type]
  rescue StandardError
    Rollbar.error('Invalid scope for AggregatedAnswer', @aggregated_answers_scope)
  end

  # Find all instances of a question where > x% of people responded negatively.
  # This is needed on top of demographic results because small demographic sets
  # under our threshold are excluded from demographic_results.
  def overall_results!
    sql = <<~SQL.squish
      WITH
        negative_answers AS (
          SELECT
            question_id,
            SUM(num_of_responses) AS negative
          FROM aggregated_answers
            INNER JOIN questions q ON aggregated_answers.question_id = q.id
            JOIN sections ON q.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
          WHERE assessment_id = #{@assessment.id}
            AND surveys.respondent_type = #{respondent_type_num}
            /* Only likert/l+na questions */
            AND q.response_type IN (0, 3)
            /* Handle reverse scores */
            AND CASE
                  WHEN q.reverse_score IS FALSE THEN
                    answer_value_chosen_option IN ('0'::jsonb, '1'::jsonb)
                  ELSE
                    answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
            END
          GROUP BY question_id
        ),
        not_negative_answers AS (
          SELECT
            question_id,
            SUM(num_of_responses) AS not_negative
          FROM aggregated_answers
            INNER JOIN questions q ON aggregated_answers.question_id = q.id
            JOIN sections ON q.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
          WHERE assessment_id = #{@assessment.id}
            AND surveys.respondent_type = #{respondent_type_num}
            AND q.response_type IN (0, 3)
            AND CASE
                  WHEN q.reverse_score IS FALSE THEN
                    answer_value_chosen_option NOT IN ('0'::jsonb, '1'::jsonb)
                  ELSE
                    answer_value_chosen_option NOT IN ('3'::jsonb, '4'::jsonb)
            END
          GROUP BY question_id
        ),
        question_answers AS (
          SELECT
            /* It's possible there are NO negative or NO positive answers so
               coalesce _everything_ */
            COALESCE(n.question_id, p.question_id) AS question_id,
            COALESCE(n.negative, 0) AS negative,
            COALESCE(p.not_negative, 0) AS not_negative,
            COALESCE(n.negative, 0) + COALESCE(p.not_negative, 0) AS total,
            /* There should at least be _one_ answer somewhere so this can't
               be divide by zero... */
            100 * (COALESCE(n.negative::float, 0) / (COALESCE(n.negative, 0) + COALESCE(p.not_negative, 0))) AS percent_negative
          FROM negative_answers n
            /* Full outer join because a question might have no positive OR no
            negative answers for the matching demographic. */
            FULL OUTER JOIN not_negative_answers p ON
              n.question_id = p.question_id
        )
      SELECT *
      FROM question_answers
        JOIN questions ON questions.id = question_answers.question_id
      WHERE
        /* Only questions where overall percent negative is > a threshold */
        percent_negative > #{THRESHOLD}
        /* Only questions deemed worthy of flagging */
        AND questions.important IS TRUE
      ORDER BY percent_negative DESC

    SQL

    ActiveRecord::Base.connection.exec_query(sql).map { |r| Result.new(r) }
  end

  # Collect together all instances of a question where > x% of single
  # demographics (e.g. 'male', not 'male, muslim') with more than x respondents
  # responded negatively. Obviously this only applies to likert questions.
  #
  # Do this by counting up all the negative answers, and non-negative answers
  # and use PSQL `GROUPING SETS` to make all the permutations.
  #
  # (if you want to do combo demographics, make it one big GROUPING SET
  # instead)
  def demographic_results!
    sql = <<~SQL.squish
      WITH
        negative_answers AS (
          SELECT
            question_id,
            #{@demographics.join(", ")},
            SUM(num_of_responses) AS negative

          FROM aggregated_answers
            INNER JOIN questions q ON aggregated_answers.question_id = q.id
            JOIN sections ON q.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
          WHERE assessment_id = #{@assessment.id}
            AND surveys.respondent_type = #{respondent_type_num}
            /* Only likert/l+na questions */
            AND q.response_type IN (0, 3)
            /* Handle reverse scores */
            AND CASE
                  WHEN q.reverse_score IS FALSE THEN
                    answer_value_chosen_option IN ('0'::jsonb, '1'::jsonb)
                  ELSE
                    answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
            END
          GROUP BY question_id, #{grouping_sets_clause}
        ),

        not_negative_answers AS (
          SELECT
            question_id,
            #{@demographics.join(", ")},
            SUM(num_of_responses) AS not_negative

          FROM aggregated_answers
            INNER JOIN questions q ON aggregated_answers.question_id = q.id
            JOIN sections ON q.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
          WHERE assessment_id = #{@assessment.id}
            AND surveys.respondent_type = #{respondent_type_num}
            AND q.response_type IN (0, 3)
            AND CASE
                  WHEN q.reverse_score IS FALSE THEN
                    answer_value_chosen_option NOT IN ('0'::jsonb, '1'::jsonb)
                  ELSE
                    answer_value_chosen_option NOT IN ('3'::jsonb, '4'::jsonb)
            END
          GROUP BY question_id, #{grouping_sets_clause}
        ),

        question_answers AS (
          SELECT
            /* It's possible there are NO negative or NO positive answers so
               coalesce _everything_ */
            COALESCE(n.question_id, p.question_id) AS question_id,
            COALESCE(n.negative, 0) AS negative,
            COALESCE(p.not_negative, 0) AS not_negative,
            COALESCE(n.negative, 0) + COALESCE(p.not_negative, 0) AS total,
            /* There should at least be _one_ answer somewhere so this can't
               be divide by zero... */
            100 * (COALESCE(n.negative::float, 0) / (COALESCE(n.negative, 0) + COALESCE(p.not_negative, 0))) AS percent_negative
          FROM negative_answers n
            /* Full outer join because a question might have no positive OR no
            negative answers for the matching demographic. */
            FULL OUTER JOIN not_negative_answers p ON
              n.question_id = p.question_id AND
              #{demographics_join_clause}
            WHERE
              #{excluded_demographics("n")}
              AND #{excluded_demographics("p")}
        )
      SELECT *
      FROM question_answers
        JOIN questions ON questions.id = question_answers.question_id
      WHERE
        /* Only demographics that meet our reporting threshold */
        total >= #{Rails.configuration.minimum_granularity}
        /* Only questions where overall percent negative is > a threshold */
        AND percent_negative > #{THRESHOLD}
        /* Only questions deemed worthy of flagging */
        AND questions.important IS TRUE
      ORDER BY percent_negative DESC
    SQL

    ActiveRecord::Base.connection.exec_query(sql).map { |r| Result.new(r) }
  end

  def demographics_join_clause
    @demographics.map { |d| demographic_join_phrase(d) }.join(' AND ')
  end

  # Note the use of NULL-safe `IS NOT DISTINCT FROM` because we specifically
  # need to join rows up on NULL values.
  def demographic_join_phrase(demographic)
    "n.#{demographic} IS NOT DISTINCT FROM p.#{demographic}"
  end

  # Generate the GROUPING SETS clause
  def grouping_sets_clause
    "GROUPING SETS (#{@demographics.map { |d| "(#{d})" }.join(",")})".freeze
  end

  # Snippet of SQL that refers to the demographics we don't want to group
  # up e.g. 'prefer not to say'.
  # TODO: stop hardcoding these in this file.
  def excluded_demographics(table)
    case @aggregated_answers_scope
    when :staff
      <<~SQL.squish.freeze
        ((#{table}.gender IS NULL OR #{table}.gender != 5)
        AND (#{table}.sex IS NULL OR #{table}.sex != 2)
        AND (#{table}.sexuality IS NULL OR #{table}.sexuality != 2)
        AND (#{table}.religion IS NULL OR #{table}.religion != 6)
        AND (#{table}.parental_status IS NULL OR #{table}.parental_status != 4)
        AND (#{table}.disability IS NULL OR #{table}.disability != 2)
        AND (#{table}.ethnic_group IS NULL OR #{table}.ethnic_group != 18))
      SQL
    when :student
      <<~SQL.squish.freeze
        ((#{table}.sex IS NULL OR #{table}.sex != 3)
        AND (#{table}.ethnic_group IS NULL OR #{table}.ethnic_group != 7)
        AND (#{table}.religion IS NULL OR #{table}.religion != 6)
        AND (#{table}.age_group IS NULL OR #{table}.age_group != 6)
        AND (#{table}.parental_status IS NULL OR #{table}.parental_status != 2)
        AND (#{table}.socio_economic_status IS NULL OR #{table}.socio_economic_status != 3))
      SQL
    else
      Rollbar.error('Invalid scope for AggregatedAnswer', @aggregated_answers_scope)
    end
  end
end
