module AnswersHelper

  COLOUR_MAPPING = {
    yes: 'green',
    in_progress: 'orange',
    no: 'red',
    dont_know: 'blue'
  }.with_indifferent_access.freeze

  def colour_for(answer_value)
    COLOUR_MAPPING[answer_value]
  end

  def colour_for_tick_bar_width(percentage)
    case percentage
    when 0..33
      'bg-gradient-red'
    when 33..66
      'bg-gradient-orange'
    when 66..100
      'bg-gradient-green'
    end
  end

  # Takes a location and a question and returns a string for
  # correct colour in the UI.
  def representative_response_colour(location, question)
    representative_value = ProgressValue.find(
      location.self_assessment_submission
        .answers
        .find_by(question_id: question.id)
        .answer_value_id
    ).chosen_option

    colour_for(representative_value)
  end

end
