# This model connects an assessment to a survey.
# These Assessment Surveys are currently created in the registrations controller
# through the employee_survey & representative_survey.
# E.g.
#    @assessment = @organisation.assessments.create!(
#      num_of_respondents: @num_of_respondents,
#      num_of_schools: @num_of_schools,
#      employee_survey: active_employee_survey.survey,
#      representative_survey: active_representative_survey.survey
#    )
class AssessmentSurvey < ApplicationRecord
  belongs_to :assessment
  belongs_to :survey

  enum respondent_type: { employee: 0, representative: 1, student: 2 }

  validates :respondent_type, uniqueness: { scope: :assessment }
  validate :respondent_type_matches_survey

  private

  def respondent_type_matches_survey
    errors.add(:respondent_type, 'respondent_type must match the surveys respondent_type') if respondent_type != survey.respondent_type
  end
end
