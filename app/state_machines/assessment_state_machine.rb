class AssessmentStateMachine
  include Statesman::Machine

  state :setting_up, initial: true
  state :self_assessment_launched
  state :employee_assessment_launched

  transition from: :setting_up,      to: :self_assessment_launched
  transition from: :self_assessment_launched, to: :employee_assessment_launched
end
