FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence(:number, 1)

    section

    trait :lickert do
      response_type { :lickert }
    end

    trait :boolean do
      response_type { :boolean }
    end

    trait :with_answers do
      after(:create) do |question, evaluator|
        FactoryBot.create_list :answer, 5, question: question
      end
    end
  end
end
