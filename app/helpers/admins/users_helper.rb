module Admins::UsersHelper
  def display_assessment_state(current_state)
    case current_state
    when 'employee_assessment_launched'
      'Staff Survey launched'
    when 'employee_assessment_processed'
      'Staff Survey processed'
    when 'employee_assessment_closed'
      'Staff Survey closed'
    when 'student_survey_processed'
      'Both surveys processed'
    else
      current_state&.humanize
    end
  end
end
