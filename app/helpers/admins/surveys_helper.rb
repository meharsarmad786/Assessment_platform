module Admins::SurveysHelper
  def survey_type_display_name(type_name)
    case type_name
    when 'employee'
      'Staff Survey'
    when 'representative'
      'Self Assessment'
    when 'student'
      'Student Survey'
    else
      type_name.capitalize
    end
  end
end
