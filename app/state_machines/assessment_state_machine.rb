# Until 2022 December this codebase was used to serve both business and education organisations.
# But now the time has come to keep them separate and the GEC is now focused on educational organisations..
# Therefore we need to remove all data related the business side. Therefore despite the code using
# employee_assessment, on the frontend it will show staff_survey
class AssessmentStateMachine
  include Statesman::Machine

  state :unpaid, initial: true
  state :setting_up
  state :self_assessment_launched
  state :self_assessment_closed
  state :employee_assessment_launched
  state :employee_assessment_closed
  state :employee_assessment_processed

  transition from: :unpaid, to: :setting_up
  transition from: :setting_up, to: :self_assessment_launched
  transition from: :self_assessment_launched, to: :self_assessment_closed
  transition from: :self_assessment_closed, to: :employee_assessment_launched
  transition from: :employee_assessment_launched, to: :employee_assessment_closed
  transition from: :employee_assessment_closed, to: :employee_assessment_processed
end
