# A class to provide some useful methods for flagging important issues
# discovered during the assessment. Indicator questions have either `do_now` or 
# `do_next` set to true. Takes an assessment.
class IndicatorQuestionsOverview
  def initialize(assessment)
    @assessment = assessment
  end

  # Returns the number of 'do now' questions for the section that are
  # 'flagged', based on their overall score being 'bad'.
  def flagged_as(section, flag_type)
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        gender,
        SUM(
          CASE
            WHEN ((questions.reverse_score = False) AND (answer_value_chosen_option IN (to_jsonb(0), to_jsonb(1))))
            OR ((questions.reverse_score = True) AND (answer_value_chosen_option IN (to_jsonb(3), to_jsonb(4))))
            THEN num_of_responses
            ELSE 0
          END
        ) AS negative_answers,
        SUM(SUM(num_of_responses)) OVER (partition by question_id) AS total_answers
      FROM
        aggregated_answers
        JOIN questions ON question_id = questions.id
      WHERE assessment_id = #{@assessment.id}
        AND questions.section_id = #{section.id}
        AND questions.#{flag_type} IS TRUE
      GROUP BY question_id, gender
    SQL

    # Count up any situations where a gender group has a bad score for
    # a question. Don't double-count a question
    flagged_question_ids = []
    ActiveRecord::Base.connection.exec_query(query).each do |result|
      next if flagged_question_ids.include?(result['id'])
      if (result['negative_answers'].to_f / result['total_answers'].to_f) > 0.3
        flagged_question_ids.push(result['id'])
      end
    end

    flagged_question_ids.length
  end

  # Returns a breakdown of whether the question has a bad score for a
  # particular gender. 
  def flag_percentages_for(question)
    return nil unless question.do_now? || question.do_next?

    query = <<-SQL.squish
      SELECT
        gender,
        SUM(
          CASE
            WHEN ((questions.reverse_score = False) AND (answer_value_chosen_option IN (to_jsonb(0), to_jsonb(1))))
            OR ((questions.reverse_score = True) AND (answer_value_chosen_option IN (to_jsonb(3), to_jsonb(4))))
            THEN num_of_responses
            ELSE 0
          END
        ) AS negative_answers,
        SUM(num_of_responses) AS total_answers
      FROM
        aggregated_answers
        JOIN questions ON question_id = questions.id
      WHERE assessment_id = #{@assessment.id}
      AND question_id = #{question.id}
      GROUP BY gender
    SQL

    ActiveRecord::Base.connection.exec_query(query).each_with_object([]) do |row, acc|
      acc.push(row) if row['negative_answers'] > 0
    end
  end

end
