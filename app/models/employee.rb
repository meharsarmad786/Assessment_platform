class Employee < ApplicationRecord
  belongs_to :organisation

  has_many :employee_assessments, dependent: :destroy
  has_one :current_assessment,
    -> (employee) { employee.employee_assessments.in_progress.order(created_at: :desc)},
    class_name: 'EmployeeAssessment'

  validates_presence_of :email
end
