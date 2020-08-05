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
end
