FactoryBot.define do
  factory :assessment do
    organisation

    trait :self_assessment_launched do
      after(:create) do |assessment, evaluator|
        assessment.transition_to! :self_assessment_launched
      end
    end
  end
end
