module SectionsHelper
  
  # Returns all the classes for a score circle on the representatives page,
  # for an entire section (the summed up number circle)
  def section_score_classes_for(score, colour)
    classes = " border-#{colour}-score"
    if score > 0
      classes += " bg-gradient-#{colour}"
    else
      classes += " border-2 md:border-4"
    end

    classes
  end

end
