class Employee < ApplicationRecord
  belongs_to :organisation

  has_many :employee_assessments, dependent: :destroy

  validates_presence_of :email
end
