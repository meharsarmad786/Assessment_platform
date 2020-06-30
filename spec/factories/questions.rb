FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence(:number, 1)
    response_type { :likert }
    association :section

    trait :with_answers do
      after(:create) do |question, evaluator|
        FactoryBot.create_list :answer, 5, question: question
      end
    end
  end
end
