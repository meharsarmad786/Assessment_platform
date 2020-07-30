class AssessmentStateMachine
  include Statesman::Machine

  state :setting_up, initial: true
  state :self_assessment_launched
  state :self_assessment_closed
  state :employee_assessment_launched
  state :employee_assessment_closed
  state :employee_assessment_processed

  transition from: :setting_up,      to: :self_assessment_launched
  transition from: :self_assessment_launched, to: :self_assessment_closed
  transition from: :self_assessment_closed, to: :employee_assessment_launched
  transition from: :employee_assessment_launched, to: :employee_assessment_closed
  transition from: :employee_assessment_closed, to: :employee_assessment_processed
end
