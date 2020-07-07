# Base class for self/employee assessment results
class Result < ApplicationRecord
  self.abstract_class = true

  has_one :submission, as: :result, inverse_of: :result, dependent: :destroy

  has_many :answers, through: :submission, dependent: :destroy

  scope :submitted, -> { 
    joins(:submission).
    where.not(submissions: {submitted_at: nil})
  }

end
