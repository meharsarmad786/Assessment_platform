# Until 2022 December this codebase was used to serve both business and education organisations.
# But now the time has come to keep them separate and the GEC is now focused on educational organisations..
# In order to make the code changes as simple and as efficient as possible the state names were kept the same,
# but employee assessment on the frontend is displayed as staff survey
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
