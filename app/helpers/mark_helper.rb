# These are a collection of helpers needed for the mark widget
module MarkHelper

  # Takes a mark and some upper and lower bounds and returns a bool showing
  # if the mark is within the bounds.
  # Note: The upper_bound default is 101 because Assessments can
  # have a mark of 100.
  def mark_within_bounds(mark, lower_bound, upper_bound = 101)
    mark && mark >= lower_bound && mark < upper_bound
  end

  # Returns the background colour for the mark widget.
  def mark_background_for(assessment)
    case assessment.mark
    when nil, lt(60)
      'bg-red-score'
    when lt(70)
      'bg-pink'
    when lt(80)
      'bg-yellow-dark'
    else
      'bg-blue-dark-sky'
    end
  end

  # Returns the title text colour for the mark widget.
  def mark_title_colour_for(assessment)
    case assessment.mark
    when nil, lt(60)
      'text-white'
    when lt(70)
      'text-black'
    when lt(80)
      'text-blue-dark-sky'
    else
      'text-yellow-dark'
    end
  end

  # Returns the award text on the mark widget.
  def mark_award_text_for(assessment)
    if assessment.mark.nil? || assessment.mark < 60
      return'You can now display your GEC membership Mark for 2020'
    end

    mark = case assessment.mark
    when lt(70)
      'PASS'
    when lt(80)
      'MERIT'
    else
      'DISTINCTION'
    end

    return "You have been awarded a #{mark} for 2020"
  end

  # Returns the award text colour on the mark widget.
  def mark_award_text_colour_for(assessment)
    case assessment.mark
    when nil, lt(60)
      'text-white'
    when lt(70)
      'text-black'
    when lt(80)
      'text-black'
    else
      'text-white'
    end
  end

  # Returns the mark badge on the mark widget.
  def mark_badge_for(assessment)
    case assessment.mark
    when nil, lt(60)
      image_tag 'badges/gec-official-member-badge.png', alt: 'GEC official member badge', class: 'w-40 md:w-full'
    when lt(70)
      image_tag 'badges/gec-mark-pass-badge.png', alt: 'GEC official Pass badge', class: 'w-40 md:w-full'
    when lt(80)
      image_tag 'badges/gec-mark-merit-badge.png', alt: 'GEC official Merit badge', class: 'w-40 md:w-full'
    else
      image_tag 'badges/gec-mark-distinction-badge.png', alt: 'GEC official Distinction badge', class: 'w-40 md:w-full'
    end
  end

  private
  # Little less_than helper for the case statements
  def lt(n)
    Proc.new {|x| x < n}
  end
end
