module SectionsHelper
  
  BASE_SECTION_SCORE_CLASSES = <<~CLASSES.squish
    w-4 h-4 md:w-8 md:h-8 rounded-full border-solid text-white text-center
    text-shadow flex items-center justify-center font-mono
  CLASSES

  # Returns all the classes for a score circle on the representatives page,
  # for an entire section (the summed up number circle)
  def section_score_classes_for(score, colour)
    classes = BASE_SECTION_SCORE_CLASSES
    classes += " border-#{colour}-score"
    if score > 0
      classes += " bg-gradient-#{colour}"
    else
      classes += " border-2 md:border-4"
    end

    classes
  end

end
