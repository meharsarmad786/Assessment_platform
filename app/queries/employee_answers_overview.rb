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

    agg_answers_and_questions = @aggregated_answers
      .joins(:question)
      .where(questions: {section_id: section.id})

    agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        chosen_option,
        false
      )
      .or(agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        opposite_option(chosen_option),
        true
      ))
      .sum(:num_of_responses)
  end

  # As above, but for a particular question
  def question_score_for(question, chosen_option)
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?

    agg_answers_and_questions = @aggregated_answers
      .joins(:question)
      .where(question_id: question.id)

    agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        chosen_option,
        false
      )
      .or(agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        opposite_option(chosen_option),
        true
      ))
      .sum(:num_of_responses)
  end

  private
  # Takes a LikertValue chosen_option enum value and returns the matching enum
  # value for questions where reverse_score is True.
  def opposite_option(chosen_option)
    (LikertValue.chosen_options.count - 1) - chosen_option
  end
end
