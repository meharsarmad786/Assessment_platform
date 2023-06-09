class Employee < ApplicationRecord
  belongs_to :organisation
  # We don't use Devise for authentication - we handle that manually with our
  # magic links. But we do want to use Devise for its lifecycle methods
  # (like sign_in) and other models.
  #
  # TODO: If/when we add passwords to employees, we'll have an easier time if
  # we turn our magic links implementation into a Devise strategy a la
  # <https://github.com/abevoelker/devise-passwordless/> (shame @abevoelker
  # wrote that after we built the GEC).
  devise :rememberable, remember_for: 1.year

  has_many :staff_surveys, dependent: :destroy
  has_one :current_assessment,
    -> (employee) { employee.staff_surveys.in_progress.order(created_at: :desc) },
    class_name: 'StaffSurvey'

  validates_presence_of :email

  # Takes an assessment and returns a boolean, for whether the employee has
  # a submission for the assessment.
  def has_submitted_for?(assessment)
    staff_surveys.includes(:submission)
      .where(submissions: { assessment: assessment })
      .count > 0
  end

  def mixpanel_user_role
    'Employee'
  end

  def mixpanel_user_id
    "employee-#{id}"
  end
end
