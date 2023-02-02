class Student < ApplicationRecord
  belongs_to :organisation
  has_many :student_surveys, dependent: :destroy
  has_one :current_assessment,
    -> (employee) { employee.student_surveys.in_progress.order(created_at: :desc) },
    class_name: 'StudentSurvey'

  # Takes an assessment and returns a boolean, for whether the employee has
  # a submission for the assessment.
  def has_submitted_for?(assessment)
    student_surveys.includes(:submission)
      .where(submissions: { assessment: assessment })
      .count > 0
  end
end
