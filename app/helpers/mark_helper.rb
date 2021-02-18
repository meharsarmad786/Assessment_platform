# These are a collection of helpers needed for the mark widget
module MarkHelper
  # Returns the background colour for the mark widget.
  def mark_background_for(assessment)
    case assessment.grade
    when nil
      'bg-red-score'
    when 'pass'
      'bg-pink'
    when 'merit'
      'bg-yellow-dark'
    else
      'bg-blue-dark-sky'
    end
  end

  # Returns the title text colour for the mark widget.
  def mark_title_colour_for(assessment)
    case assessment.grade
    when nil
      'text-white'
    when 'pass'
      'text-black'
    when 'merit'
      'text-blue-dark-sky'
    else
      'text-yellow-dark'
    end
  end

  # Returns the award text on the mark widget.
  def mark_award_text_for(assessment)
    unless assessment.grade
      return "You can now display your GEC Membership Mark for #{Date.today.year}"
    end

    "You have been awarded a #{assessment.grade.upcase} for #{Date.today.year}"
  end

  # Returns the award text colour on the mark widget.
  def mark_award_text_colour_for(assessment)
    case assessment.grade
    when nil
      'text-white'
    when 'pass'
      'text-black'
    when 'merit'
      'text-black'
    else
      'text-white'
    end
  end

  # Returns the mark badge on the mark widget.
  def mark_badge_for(assessment)
    unless assessment.grade
      return image_tag(
        'badges/gec-official-member-badge.png',
        alt: 'GEC official member badge',
        class: 'w-40 md:w-full'
      )
    end

    image_tag(
      "badges/gec-mark-#{assessment.grade}-badge.png",
      alt: "GEC official #{assessment.grade.capitalize} badge",
      class: 'w-40 md:w-full'
    )
  end
end
