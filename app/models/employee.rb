class Employee < ApplicationRecord
  belongs_to :organisation

  has_many :employee_assessments

  validates_presence_of :email
end
