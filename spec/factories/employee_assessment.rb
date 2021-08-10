FactoryBot.define do
  factory :employee_assessment do
    employee
    sex { 0 }
    gender { 0 }
    sexuality { 0 }
    religion { 0 }
    parental_status { 0 }
    disability { 0 }
    belief_in_equal_opportunities { 0 }
    ethnic_group { 0 }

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
