class EmployeeAssessment < ApplicationRecord
  belongs_to :user
  has_one :submission, as: :assessment
  has_many :answers, through: :submission, dependent: :destroy
end
