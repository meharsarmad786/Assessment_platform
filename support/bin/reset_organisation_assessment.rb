#!/usr/bin/env ruby

# This script resets an organisation's assessment by destroying the current assessment
# and creating a new one with the same number of respondents they paid for.
# The script also updates the organisation's membership_active_until date.
#
# Usage:
#
# Run the script with the desired organisation name as the ORG_NAME environment variable:
#    ORG_NAME='organisation_name' ./support/bin/reset_organisation_assessment.rb
#
# Example:
#    ORG_NAME='test' ./support/bin/reset_organisation_assessment.rb

require_relative '../../config/environment'

def reset_organisation_assessment(organisation_name)
  organisation = Organisation.find_by_name!(organisation_name)
  current_assessment = organisation.current_assessment

  num_of_respondents = current_assessment.num_of_respondents
  students_on_role = current_assessment.students_on_role
  current_assessment.destroy

  active_employee_survey = ActiveSurvey.find_by!(respondent_type: :employee)
  active_representative_survey = ActiveSurvey.find_by!(respondent_type: :representative)
  active_student_survey = ActiveSurvey.find_by!(respondent_type: :student)

  organisation.assessments.create!(
    num_of_respondents: num_of_respondents,
    employee_survey: active_employee_survey.survey,
    representative_survey: active_representative_survey.survey,
    students_on_role: students_on_role,
    student_survey: active_student_survey.survey
  )

  organisation.update!(membership_active_until: 1.year.from_now)

  organisation.reload.current_assessment.transition_to! :setting_up
  organisation.enable_student_surveys!
end

organisation_name = ENV['ORG_NAME']
if organisation_name.nil? || organisation_name.empty?
  puts 'Please provide an organisation name using the ORG_NAME environment variable.'
  exit 1
end

reset_organisation_assessment(organisation_name)
puts 'Organisation assessment has been successfully reset.'
