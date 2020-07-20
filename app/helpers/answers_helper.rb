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

  def percentage_for_colour_bar(section, enum_value, assessment_overview)
    total = 0
    LikertValue.chosen_options.each do |answer, enum_value|
      total += assessment_overview.overall_score_for(section, enum_value)
    end
    if enum_value == :strongly_agree || enum_value == :agree
      return 1
    elsif
  end

end
