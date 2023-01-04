module Admins::UsersHelper
  def display_assessment_state(current_state)
    case current_state
    when 'employee_assessment_launced'
      'Staff survey launched'
    when 'employee_assessment_processed'
      'Staff survey processed'
    when 'employee_assessment_closed'
      'Staff survey closed'
    else
      current_state.humanize
    end
  end
end
