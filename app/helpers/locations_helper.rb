module LocationsHelper

  # Colours for different self assessment statuses
  def status_colour_for(self_assessment_status)
    case self_assessment_status
    when 'unstarted'
      return 'red'
    when 'in_progress'
      return 'orange-dark'
    when 'submitted'
      return 'green'
    end
  end
end
