FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence :number

    trait :likert do
      response_type { :likert }
      association(:section, :employee)
    end

    trait :progress do
      response_type { :progress }
      association(:section, :representative)
    end

    trait :with_answers do
      after(:create) do |question, evaluator|
        create_list :answer, 5, question.response_type, question: question
      end
    end
  end
end
