FactoryBot.define do
  factory :submission do
    assessment

    trait :representative do
      association :result, factory: :self_assessment
    end

    trait :employee do
      association :result, factory: :employee_assessment
    end
  end
end
