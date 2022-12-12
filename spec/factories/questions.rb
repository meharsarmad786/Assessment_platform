FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence :number

    trait :likert do
      response_type { :likert }
      association(:section, :business_employee)
    end

    trait :reverse do
      reverse_score { true }
    end

    #TODO delete once all business code is removed, but for now it remains to prevent other tests from breaking
    trait :progress do
      response_type { :progress }
      association(:section, :business_representative)
    end

    trait :progress2 do
      response_type { :progress }
      association(:section, :school_representative)
    end

    trait :tick do
      response_type { :tick }
      association(:section, :business_employee)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end

    trait :rep_tick do
      response_type { :tick }
      association(:section, :business_representative)
      options { 5.times.map { FFaker::Lorem.phrase } }
    end

    trait :likert_na do
      response_type { :likert_na }
      association(:section, :business_employee)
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
