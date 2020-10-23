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

  def colour_for_tick_bar(percentage)
    case percentage
    when 0..33
      'bg-gradient-light-purple text-black'
    when 33..66
      'bg-gradient-mid-purple text-black'
    when 66..100
      'bg-gradient-purple text-white'
    end
  end
end
