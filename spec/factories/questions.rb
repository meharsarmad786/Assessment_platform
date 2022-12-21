FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence :number

    trait :likert do
      response_type { :likert }
      association(:section, :employee)
    end

    trait :reverse do
      reverse_score { true }
    end

    trait :progress do
      response_type { :progress }
      association(:section, :representative)
    end

    trait :tick do
      response_type { :tick }
      association(:section, :employee)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end

    trait :rep_tick do
      response_type { :tick }
      association(:section, :representative)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end

    trait :likert_na do
      response_type { :likert_na }
      association(:section, :employee)
    end

    trait :optional do
      required { false }
    end

    trait :with_answers do
      after(:create) do |question, _evaluator|
        create_list :answer, 5, question.response_type, question: question
      end
    end
  end
end
