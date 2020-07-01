# Base class for self/employee assessments
class Assessment < ApplicationRecord
  self.abstract_class = true

  # TODO: For now; employee assessments will actually belong to employees.
  belongs_to :user

  has_one :submission, as: :assessment

  scope :submitted, -> { 
    joins(:submission).
    where.not(submissions: {submitted_at: nil})
  }

  has_many :answers, through: :submission, dependent: :destroy
end
