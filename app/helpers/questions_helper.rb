module QuestionsHelper

  # Returns all the classes for a score squircle on the representative
  # results page.
  def question_score_classes_for(score, colour)
    classes = " border-#{colour}-score"
    if score > 0 
      classes += " bg-gradient-#{colour}"
    else
      classes += " border md:border-2"
    end

    classes
  end

  # Picks the colour for the flag indicator, based on whether a question is marked
  # as 'Do now' or 'Do next'
  def flag_colour_for(question)
    if question.do_now?
      'red'
    elsif question.do_next?
      'orange-dark'
    end
  end

  def flag_percentages_to_sentence(percentages)
    percentages.map do |row|
      label = t("employee_assessment.groups_of_gender.#{EmployeeAssessment.genders.key(row['gender'].to_i)}")
      ">30% of #{label}"
    end.to_sentence + " gave a negative response"
  end

  # If a pair of tick box questions have different options they cannot be
  # rendered on the same table, so we need to sort the tickbox questions by
  # their tickbox options.
  def group_tick_questions_by_options?(questions)
    collections = questions.each_with_object({}) do |question, accumulator_hash|
      accumulator_hash[question.options] ||= []
      accumulator_hash[question.options].push(question)
    end
    return collections.values
  end
end
