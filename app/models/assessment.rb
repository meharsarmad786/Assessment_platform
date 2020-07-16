class Assessment < ApplicationRecord
  belongs_to :organisation

  has_many :assessment_transitions, autosave: false, dependent: :destroy

  has_many :submissions
  has_many :self_assessments, through: :submissions, source: :result, source_type: 'SelfAssessment'
  has_many :employee_assessments, through: :submissions, source: :result, source_type: 'EmployeeAssessment'

  include Statesman::Adapters::ActiveRecordQueries[
    transition_class: AssessmentTransition,
    initial_state: :setting_up
  ]

  delegate :transition_to!, :transition_to, :current_state, :in_state?, to: :state_machine

  def state_machine
    @state_machine ||= AssessmentStateMachine.new(self, transition_class: AssessmentTransition)
  end

  def gender_information_complete?
    !!gender_pay_gap && !!female_led && !!equal_leadership && !!equal_management
  end

  # Check whether all the self-assessments have been submitted for this assessment.
  def self_assessment_complete?
    return false if current_state == :setting_up

    if organisation.representatives.none?
      self_assessments.submitted.exists?
    else
      organisation.locations.size == self_assessments.size
    end
  end
end
