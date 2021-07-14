# Surveys can be marked as 'Active' when they are no longer draft.
# Active surveys are the ones currently in use and should not be edited unless for typos.
# There should only be one active survey per respondent_type + organisation_type combination
class ActiveSurvey < ApplicationRecord
  belongs_to :survey

  enum respondent_type: { employee: 0, representative: 1 }
  enum organisation_type: { business: 0, school: 1 }

  validates :respondent_type, presence: true, uniqueness: { scope: :organisation_type }
  validates :organisation_type, presence: true, uniqueness: { scope: :respondent_type }
  validate :respondent_type_matches_survey
  validate :organisation_type_matches_survey

  private
  # To do - these validators are re-used in AssessmentSurvey, move to class to share
  def respondent_type_matches_survey
    errors.add(:respondent_type, 'respondent_type must match the surveys respondent_type') if self.respondent_type != self.survey&.respondent_type
  end

  def organisation_type_matches_survey
    errors.add(:organisation_type, 'organisation_type must match the surveys organisation_type') if self.organisation_type != self.survey&.organisation_type
  end
end
