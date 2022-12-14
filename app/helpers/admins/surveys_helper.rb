module Admins::SurveysHelper
  def survey_type_display_name(type_name)
    case type_name
    when 'business'
      'Business'
    when 'school'
      'Education'
    when 'employee'
      'Employee Assessment'
    when 'representative'
      'Self Assessment'
    else
      type_name.capitalize
    end
  end
end
# TODO: remove business once business code is removed
