class Location < ApplicationRecord
  belongs_to :assessment
  belongs_to :representative, class_name: 'User', inverse_of: :representative_for, optional: true

  validates :name, uniqueness: { scope: :assessment }, presence: true

  has_many :submissions, dependent: :destroy
  has_many :aggregated_answers, dependent: :destroy

  has_one :self_assessment_submission,
    -> { where(result_type: 'SelfAssessment') },
    class_name: 'Submission'

  validate :rep_assoc_with_one_org

  belongs_to :country, inverse_of: :locations

  def rep_assoc_with_one_org
    return unless representative
    orgs = []

    # This location's org
    orgs << assessment.organisation
    # The rep's other orgs
    orgs << representative.owner_of
    orgs << representative.viewable_organisation

    if representative.representative_for.any?
      representative.representative_for.each do |location|
        orgs << location.assessment.organisation
      end
    end

    if orgs.compact.uniq.count > 1
      errors.add(:base, "#{representative.email} is associated with another organisation.")
    end
  end

  def has_temp_representative?
    temp_representative_name.present? && temp_representative_email.present?
  end

  def self_assessment_status
    return 'unstarted' if self_assessment_submission.nil?
    return 'in_progress' if self_assessment_submission.submitted_at.nil?
    'submitted'
  end
end
