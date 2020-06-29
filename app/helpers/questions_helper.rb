module QuestionsHelper

  BASE_QUESTION_SCORE_CLASSES = <<~CLASSES.squish
    w-4 h-4 md:w-7 md:h-7 border-solid rounded-md text-white text-center
    text-shadow font-mono flex items-center justify-center
  CLASSES

  # Returns all the classes for a score squircle on the representative
  # results page.
  def question_score_classes_for(score, colour)
    classes = BASE_QUESTION_SCORE_CLASSES
    classes += " border-#{colour}-score"
    if score > 0 
      classes += " bg-gradient-#{colour}"
    else
      classes += " border-2"
    end

    classes
  end
end
