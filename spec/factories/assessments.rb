FactoryBot.define do
  factory :assessment do
    organisation

    num_of_respondents { 1000 }

    gender_pay_gap  { 10 }
    female_led { true }
    equal_leadership { true }
    equal_management { true }
    paid { true }

    trait :self_assessment_launched do
      after(:create) do |assessment, evaluator|
        assessment.transition_to! :self_assessment_launched
      end
    end

    trait :unpaid do
      paid { false }
    end
  end
end
