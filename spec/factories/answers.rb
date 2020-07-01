FactoryBot.define do
  factory :answer do
    question
    association :submission, :representative

    trait :likert do
      association :answer_value, factory: :likert_value
    end

    trait :progress do
      association :answer_value, factory: :progress_value
    end
  end
end
