class Location < ApplicationRecord
  belongs_to :organisation, inverse_of: :locations
  belongs_to :representative, class_name: 'User', inverse_of: :representative_for, optional: true

  validates :name, uniqueness: { scope: :organisation }, presence: true

  has_many :submissions, dependent: :destroy

  has_one :self_assessment_submission, 
    ->(location) { location.submissions.where(result_type: 'SelfAssessment') },
    class_name: 'Submission'

  def has_temp_representative?
    temp_representative_name.present? && temp_representative_email.present?
  end

  def self_assessment_status
    return 'unstarted' if self_assessment_submission.nil?
    return 'in_progress' if self_assessment_submission.submitted_at.nil?
    return 'submitted'
  end
end
