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

  def percentage_for_colour_bar(section, assessment_overview)
    color_bar = { green: 0, amber: 0, red: 0 }

    LikertValue.chosen_options.each do |answer, enum_value|
      num_of_responses = assessment_overview.overall_score_for(section, enum_value)
      # Always add the number of responses to Green
      color_bar[:green] += num_of_responses
      # Add neutral or worse to Amber
      if enum_value <= 2
        color_bar[:amber] += num_of_responses
      end
      # Add negative responses to Red
      if enum_value < 2
        color_bar[:red] += num_of_responses
      end
    end

    return color_bar
  end

end
