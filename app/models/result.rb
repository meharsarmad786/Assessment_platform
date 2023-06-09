# Base class for
#   - self assessment results
#   - staff survey results
#   - student survey results

# Models that inherit from Result must define a survey_type method
# Gotcha: survey_type needs to match one of the values of our respondent_type enum
#         See is_completed? in Submission.rb.
class Result < ApplicationRecord
  self.abstract_class = true

  has_one :submission, as: :result, inverse_of: :result, dependent: :destroy

  has_many :answers, through: :submission, dependent: :destroy

  scope :submitted, -> {
    joins(:submission)
      .where.not(submissions: { submitted_at: nil })
  }

  scope :in_progress, -> {
    left_joins(:submission)
      .where(submissions: { submitted_at: nil })
  }

  delegate :is_completed?, :first_incomplete_section, to: :submission
end
