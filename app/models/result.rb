# Base class for self/employee assessment results
class Result < ApplicationRecord
  self.abstract_class = true

  has_one :submission, as: :result, inverse_of: :result, dependent: :destroy

  has_many :answers, through: :submission, dependent: :destroy

  scope :submitted, -> { 
    joins(:submission).
    where.not(submissions: {submitted_at: nil})
  }

  scope :in_progress, -> {
    left_joins(:submission).
    where(submissions: {submitted_at: nil})
  }

  delegate :is_completed?, :first_incomplete_section, to: :submission

end
