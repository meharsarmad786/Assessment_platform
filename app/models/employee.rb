class Employee < ApplicationRecord
  belongs_to :organisation

  has_many :employee_assessments, dependent: :destroy
  has_one :current_assessment,
    -> (employee) { employee.employee_assessments.in_progress.order(created_at: :desc)},
    class_name: 'EmployeeAssessment'

  validates_presence_of :email

  # Takes an assessment and returns a boolean, for whether the employee has
  # a submission for the assessment.
  def has_submitted_for?(assessment)
    employee_assessments.includes(:submission)
      .where(submissions: { assessment: assessment })
      .count > 0
  end
end
