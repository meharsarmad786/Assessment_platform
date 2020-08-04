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

end
