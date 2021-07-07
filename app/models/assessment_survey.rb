class AssessmentSurvey < ApplicationRecord
  belongs_to :assessment
  belongs_to :survey

  enum respondent_type: { employee: 0, representative: 1 }

  # validates :respondent_type, uniqueness: { scope: :assessment }
  # validate :respondent_type_matches_survey

  # private

  # def respondent_type_matches_survey
  #   errors.add(:respondent_type, 'respondent_type must match the surveys respondent_type') if self.respondent_type != self.survey.respondent_type
  # end
end
