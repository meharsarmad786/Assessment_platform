module DemographicsHelper
  def demographic_filters_for(question, survey_type)
    if survey_type == :staff
      StaffSurvey.filterable_demographics_by_version(question.section.survey.demographics_version)
    elsif survey_type == :student
      StudentSurvey.demographics_filterable
    else
      []
    end
  end
end
