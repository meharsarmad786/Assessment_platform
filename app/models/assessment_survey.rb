class AssessmentSurvey < ApplicationRecord
  belongs_to :assessment
  belongs_to :survey
  belongs_to :respondent_type

  validates :respondent_type, uniqueness: { scope: :assessment }
end
