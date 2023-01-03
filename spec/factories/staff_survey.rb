FactoryBot.define do
  factory :staff_survey do
    employee
    sex { 0 }
    gender { 0 }
    sexuality { 0 }
    religion { 0 }
    parental_status { 0 }
    disability { 0 }
    belief_in_equal_opportunities { 0 }
    ethnic_group { 0 }

    after :create do |staff_survey|
      create :assessment, organisation: staff_survey.employee.organisation
      create :submission, result: staff_survey, assessment_id: staff_survey.employee.organisation.current_assessment.id

      # The assessment has to be launched in order to be able to have any employee
      # assessments.
      staff_survey.submission.assessment.transition_to! :setting_up
      staff_survey.submission.assessment.transition_to! :self_assessment_launched
      staff_survey.submission.assessment.transition_to! :self_assessment_closed
      staff_survey.submission.assessment.transition_to! :employee_assessment_launched
    end
  end
end
