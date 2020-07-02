FactoryBot.define do
  factory :section do
    sequence(:number, 1)
    title { FFaker::Lorem.phrase }
    duration { 5 }

    trait :representative do
      survey { :representative }
    end

    trait :employee do
      survey { :employee }
    end

    trait :with_questions do
      after(:create) do |section, evaluator|
        response_type = section.representative? ? :progress : :likert
        create_list(:question, 5, response_type: response_type, section: section)
      end
    end

    trait :with_answered_questions do
      after(:create) do |section, evaluator|
        FactoryBot.create_list :question, 5, :with_answers, :progress, section: section
      end
    end
  end
end
