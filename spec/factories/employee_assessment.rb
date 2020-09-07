FactoryBot.define do
  factory :employee_assessment do
    employee

    after :create do |employee_assessment|
      create :assessment, organisation: employee_assessment.employee.organisation
      create :submission, result: employee_assessment, assessment_id: employee_assessment.employee.organisation.current_assessment.id

      # The assessment has to be launched in order to be able to have any employee
      # assessments.
      employee_assessment.submission.assessment.transition_to! :setting_up
      employee_assessment.submission.assessment.transition_to! :self_assessment_launched
      employee_assessment.submission.assessment.transition_to! :self_assessment_closed
      employee_assessment.submission.assessment.transition_to! :employee_assessment_launched
    end
  end
end
