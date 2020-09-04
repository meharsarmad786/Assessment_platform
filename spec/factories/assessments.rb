FactoryBot.define do
  factory :assessment do
    organisation

    num_of_respondents { 1000 }

    gender_pay_gap  { 10 }
    female_led { true }
    equal_leadership { true }
    equal_management { true }

    # Once assessments have been paid for, they are in setting up mode.
    trait :setting_up do
      after(:create) do |assessment, evaluator|
        assessment.transition_to! :setting_up
      end
    end

    trait :self_assessment_launched do
      after(:create) do |assessment, evaluator|
        assessment.transition_to! :setting_up
        assessment.transition_to! :self_assessment_launched
      end
    end

    trait :employee_assessment_launched do
      after(:create) do |assessment, evaluator|
        assessment.transition_to! :setting_up
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
      end
    end

  end
end
