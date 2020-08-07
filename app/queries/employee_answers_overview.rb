# A class to provide some useful methods for reporting on a bunch of
# aggregated answers. Takes in a set of aggregated answers (as an
# ActiveRecord::Relation).
class EmployeeAnswersOverview

  def initialize(aggregated_answers)
    @aggregated_answers = aggregated_answers
  end

  # Number of people that answered `range_option` for a question
  # in `section`.
  def overall_score_for(section, range_option)
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?

    agg_answers_and_questions = @aggregated_answers
      .joins(:question)
      .where(questions: {section_id: section.id})

    count_responses_for(agg_answers_and_questions, range_option)
  end

  # As above, but for a particular question
  def question_score_for(question, range_option)
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?

    agg_answers_and_questions = @aggregated_answers
      .joins(:question)
      .where(question_id: question.id)

    count_responses_for(agg_answers_and_questions, range_option)
  end

  private
  # Returns a hash of the possible options with the corresponding enum value for
  # questions where `reverse_score` is false or true.
  def options
    {
      very_positive: { normal: 4, reverse: 0 },
      positive:      { normal: 3, reverse: 1 },
      neutral:       { normal: 2, reverse: 2 },
      negative:      { normal: 1, reverse: 3 },
      very_negative: { normal: 0, reverse: 4 }
    }
  end

  # Returns the number of responses for a given range_option, e.g. `:positive`.
  # Takes a range_option and a joined table of aggregated answers and questions.
  def count_responses_for(agg_answers_and_questions, range_option)
    agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        options[range_option][:normal],
        false
      )
      .or(agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        options[range_option][:reverse],
        true
      ))
      .sum(:num_of_responses)
  end
end
