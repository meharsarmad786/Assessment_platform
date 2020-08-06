FactoryBot.define do
  factory :answer do
    trait :likert do
      association :question, :likert
      association :submission, :employee
      association :answer_value, factory: :likert_value
    end

    trait :reverse_likert do
      association :question, :likert, :reverse
      association :submission, :employee
      association :answer_value, factory: :likert_value
    end

    trait :progress do
      association :question, :progress
      association :submission, :representative
      association :answer_value, factory: :progress_value
    end
  end
end
