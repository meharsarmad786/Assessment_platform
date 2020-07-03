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
end
