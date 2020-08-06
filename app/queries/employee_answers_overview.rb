# A class to provide some useful methods for reporting on a bunch of
# aggregated answers. Takes in a set of aggregated answers (as an
# ActiveRecord::Relation).
class EmployeeAnswersOverview

  def initialize(aggregated_answers, assessment)
    @aggregated_answers = aggregated_answers
    @assessment = assessment
  end

  # Number of people that answered `chosen_option` for a question
  # in `section`.
  def overall_score_for(section, chosen_option)
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?

    @aggregated_answers
      .joins(:question)
      .where(questions: {section_id: section.id})
      .where(answer_value_chosen_option: chosen_option)
      .sum(:num_of_responses)
  end

  # As above, but for a particular question
  def question_score_for(question, chosen_option)
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?

    @aggregated_answers
      .where(question_id: question.id)
      .where(answer_value_chosen_option: chosen_option)
      .sum(:num_of_responses)
  end

  # Returns the number of 'do now' questions for the section that are
  # 'flagged', based on their overall score being 'bad'.
  def overall_do_now_questions_flagged(section)
    # Because these are 'overall', we don't use the filtered
    # @aggregated_answers. If this needs to change, nae bother, just
    # drop #{@aggregated_answers.to_sql} in the FROM as a subquery.
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        gender,
        SUM(CASE WHEN answer_value_chosen_option IN (0, 1) THEN num_of_responses ELSE 0 END) AS negative_answers,
        SUM(SUM(num_of_responses)) OVER (partition by question_id) AS total_answers
      FROM
        aggregated_answers
        JOIN questions ON question_id = questions.id
      WHERE assessment_id = #{@assessment.id}
        AND questions.section_id = #{section.id}
        AND questions.do_now IS TRUE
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

  # As above, but for 'do next' questions.
  def overall_do_next_questions_flagged(section)
    # As above
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        gender,
        SUM(CASE WHEN answer_value_chosen_option IN (0, 1) THEN num_of_responses ELSE 0 END) AS negative_answers,
        SUM(SUM(num_of_responses)) OVER (partition by question_id) AS total_answers
      FROM
        aggregated_answers
        JOIN questions ON question_id = questions.id
      WHERE assessment_id = #{@assessment.id}
        AND questions.section_id = #{section.id}
        AND questions.do_next IS TRUE
      GROUP BY question_id, gender
    SQL

    flagged_question_ids = []
    ActiveRecord::Base.connection.exec_query(query).each do |result|
      next if flagged_question_ids.include?(result['id'])
      if (result['negative_answers'].to_f / result['total_answers'].to_f) > 0.3
        flagged_question_ids.push(result['id'])
      end
    end

    flagged_question_ids.length
  end

  # As above, but checking whether a single question has been flagged.
  def question_flagged?(question)
    # This is starting to feel like we need a SQL view we can query...
    query = <<-SQL.squish
      SELECT
        SUM(CASE WHEN answer_value_chosen_option IN (0, 1) THEN num_of_responses ELSE 0 END) AS negative_answers,
        SUM(num_of_responses) AS total_answers
      FROM
        aggregated_answers
      WHERE assessment_id = #{@assessment.id}
      AND question_id = #{question.id}
    SQL

    result = ActiveRecord::Base.connection.exec_query(query)[0]
    (result['negative_answers'].to_f / result['total_answers']) > 0.3
  end

  # Returns a breakdown of whether the question has a bad score for a
  # particular gender. TBD whether this should actually be part of the
  # calculations above.  Wouldn't be too hard to change if so.
  def question_flag_percentages_for(question)
    return nil unless question.do_now? || question.do_next?

    # As above; this is 'overall' so ignore @aggregated_answers.
    query = <<-SQL.squish
      SELECT
        gender,
        SUM(CASE WHEN answer_value_chosen_option IN (0, 1) THEN num_of_responses ELSE 0 END) AS negative_answers,
        SUM(num_of_responses) AS total_answers
      FROM
        aggregated_answers
      WHERE assessment_id = #{@assessment.id}
      AND question_id = #{question.id}
      GROUP BY gender
    SQL

    ActiveRecord::Base.connection.exec_query(query).inject([]) do |acc, row|
      acc.push(row) if row['negative_answers'] > 0
      acc
    end
  end
end
