FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence :number

    trait :reverse do
      reverse_score { true }
    end

    trait :optional do
      required { false }
    end

    trait :with_answers do
      after(:create) do |question, _evaluator|
        create_list :answer, 5, question.response_type, question: question
      end
    end

    trait :with_child_question do
      after(:create) do |question, _evaluator|
        create :question, :likert, parent_question: question, section: question.section, required: false
      end
    end

    trait :with_recommendations do
      after(:create) do |question, _evaluator|
        create_list :recommendation, 3, question: question
      end
    end

    # Staff
    trait :likert do
      response_type { :likert }
      association(:section, :employee)
    end

    trait :likert_na do
      response_type { :likert_na }
      association(:section, :employee)
    end

    trait :tick do
      response_type { :tick }
      association(:section, :employee)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end

    # Student
    trait :student_likert do
      response_type { :likert }
      association(:section, :student)
    end

    trait :student_likert_na do
      response_type { :likert_na }
      association(:section, :student)
    end

    trait :student_tick do
      response_type { :tick }
      association(:section, :student)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end

    # Champion
    trait :progress do
      response_type { :progress }
      association(:section, :representative)
    end

    trait :rep_tick do
      response_type { :tick }
      association(:section, :representative)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end
  end
end
