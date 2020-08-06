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
    section.questions.count{ |q| q.do_now? && question_flagged?(q) }
  end

  def overall_do_next_questions_flagged(section)
    section.questions.count{ |q| q.do_next? && question_flagged?(q) }
  end

  def question_flagged?(question)
    return false unless question.do_now? || question.do_next?

    # TODO: determine which answers are negative based on question.reverse_score?

    negative_answers = @aggregated_answers
      .where(question_id: question.id)
      .where(answer_value_chosen_option: [0, 1])
      .sum(:count)

    total_answers = @aggregated_answers
      .where(question_id: question.id)
      .sum(:count)

    # TODO: calculate this as a percentage for each gender
    negative_answers.to_f / total_answers.to_f > 0.3
  end

  def question_flag_percentages_for(question)
    return false unless question.do_now? || question.do_next?

    results = []

    EmployeeAssessment.genders.each do |gender, value|
      negative_answers = @aggregated_answers
        .where(question_id: question.id)
        .where(gender: value)
        .where(answer_value_chosen_option: [0, 1])
        .sum(:count)

      total_answers = @aggregated_answers
        .where(question_id: question.id)
        .where(gender: value)
        .sum(:count)

      if negative_answers > 0
        results.append({
          gender => negative_answers / total_answers
        })
      end
    end

    results
  end
end
