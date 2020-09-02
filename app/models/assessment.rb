class Assessment < ApplicationRecord
  belongs_to :organisation
  delegate :organisation_type, to: :organisation

  has_many :assessment_transitions, autosave: false, dependent: :destroy

  has_many :submissions
  has_many :self_assessments, through: :submissions, source: :result, source_type: 'SelfAssessment'
  has_many :employee_assessments, through: :submissions, source: :result, source_type: 'EmployeeAssessment'
  has_many :aggregated_answers, dependent: :destroy

  include Statesman::Adapters::ActiveRecordQueries[
    transition_class: AssessmentTransition,
    initial_state: :setting_up
  ]

  validates :num_of_respondents, numericality: { greater_than: 0 }

  delegate :transition_to!, :transition_to, :current_state, :in_state?, :last_transition, to: :state_machine

  validates :gender_pay_gap, numericality: true, allow_nil: true

  def state_machine
    @state_machine ||= AssessmentStateMachine.new(self, transition_class: AssessmentTransition)
  end

  def gender_information_complete?
    case organisation.organisation_type
    when 'business'
      not (gender_pay_gap.blank? || female_led.nil? || equal_leadership.nil? || equal_management.nil?)
    when 'school'
      not (gender_pay_gap.blank? || equal_leadership.nil? || equal_management.nil?)
    end
  end

  # Check whether all the self-assessments have been submitted for this assessment.
  # If there are no reps, then there should only be one self-assessment for the
  # entire organisation. Otherwise there should be one per rep.
  def self_assessment_complete?
    submitted_assessments = self_assessments.submitted

    return false if submitted_assessments.none?

    if organisation.representatives.none?
      submitted_assessments.any?
    else
      organisation.locations.size == submitted_assessments.size
    end
  end

  def paid
    !!paid_at
  end

end
