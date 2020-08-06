# A class to provide some useful methods for reporting on a bunch of
# aggregated answers. Takes in a set of aggregated answers (as an
# ActiveRecord::Relation).
class EmployeeAnswersOverview

  def initialize(aggregated_answers)
    @aggregated_answers = aggregated_answers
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

  def overall_do_now_questions_flagged(section)
    # Returns negative_answers and total_answers per question
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        SUM(CASE WHEN answer_value_chosen_option IN (0, 1) THEN num_of_responses ELSE 0 END) AS negative_answers,
        SUM(num_of_responses) AS total_answers
      FROM
        aggregated_answers
        JOIN questions ON question_id = questions.id
        JOIN sections ON questions.section_id = sections.id
      WHERE assessment_id = 1
        AND questions.do_now IS TRUE
      GROUP BY question_id
    SQL

    ActiveRecord::Base.connection.exec_query(query).count do |question|
      (question['negative_answers'].to_f / question['total_answers']) > 0.3
    end
  end

  def overall_do_next_questions_flagged(section)
    # As above
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        SUM(CASE WHEN answer_value_chosen_option IN (0, 1) THEN num_of_responses ELSE 0 END) AS negative_answers,
        SUM(num_of_responses) AS total_answers
      FROM
        aggregated_answers
        JOIN questions ON question_id = questions.id
        JOIN sections ON questions.section_id = sections.id
      WHERE assessment_id = 1
        AND questions.do_next IS TRUE
      GROUP BY question_id
    SQL

    ActiveRecord::Base.connection.exec_query(query).count do |question|
      (question['negative_answers'].to_f / question['total_answers']) > 0.3
    end
  end

  def question_flag_percentages_for(question)
    return false unless question.do_now? || question.do_next?

    results = []

    EmployeeAssessment.genders.each do |gender, value|
      negative_answers = @aggregated_answers
        .where(question_id: question.id)
        .where(gender: value)
        .where(answer_value_chosen_option: [0, 1])
        .sum(:num_of_responses)

      total_answers = @aggregated_answers
        .where(question_id: question.id)
        .where(gender: value)
        .sum(:num_of_responses)

      if negative_answers > 0
        results.append({
          gender => negative_answers / total_answers
        })
      end
    end

    results
  end
end
