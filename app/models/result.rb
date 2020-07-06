# Base class for self/employee assessment results
class Result < ApplicationRecord
  self.abstract_class = true

  # TODO: For now; employee results will actually belong to employees.
  belongs_to :user

  has_one :submission, as: :result
  has_many :answers, through: :submission, dependent: :destroy

  scope :submitted, -> { 
    joins(:submission).
    where.not(submissions: {submitted_at: nil})
  }

end
