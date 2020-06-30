FactoryBot.define do
  factory :submission do
    trait :representative do
      association :assessment, factory: :self_assessment
    end

    trait :employee do
      association :assessment, factory: :employee_assessment
    end
  end
end
