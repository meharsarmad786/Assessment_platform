class Assessment < ApplicationRecord
  belongs_to :organisation

  has_many :submissions

  has_many :self_assessments, through: :submissions, source: :result, source_type: 'SelfAssessment'
  has_many :employee_assessments, through: :submissions, source: :result, source_type: 'EmployeeAssessment'
end
