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

end
