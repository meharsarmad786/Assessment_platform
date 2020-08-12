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

  # Returns a hash of the percentage widths of each colour in the colour bar.
  # Takes the data being processed, either a Section or an individual Question,
  # and an Assessment Overview, either a Self Assessment Overview or an
  # Employee Answers Overview.
  def colour_bar(data, assessment_overview)
    colour_bar_totals = { green: 0, amber: 0, red: 0 }

    LikertValue.chosen_options.each do |answer, enum_value|
      if data.class.name == "Section"
        num_of_responses = assessment_overview.overall_score_for(data, enum_value)
      elsif data.class.name == "Question"
        num_of_responses = assessment_overview.question_score_for(data, enum_value)
      end
      # Always add all responses to the Green count
      colour_bar_totals[:green] += num_of_responses
      # Add neutral or worse responses to the Amber count
      if enum_value <= 2
        colour_bar_totals[:amber] += num_of_responses
      end
      # Add negative responses to the Red count
      if enum_value < 2
        colour_bar_totals[:red] += num_of_responses
      end
    end

    #  Convert the colour counts to percentages
    {
      red: colour_bar_totals[:red] == 0 ? 0 : (100 * colour_bar_totals[:red].to_f / colour_bar_totals[:green]).to_i,
      amber: colour_bar_totals[:amber] == 0 ? 0 : (100 * colour_bar_totals[:amber].to_f / colour_bar_totals[:green]).to_i,
      # Green always runs the full width of the colour bar, 100%
      green: 100
    }
  end
end
