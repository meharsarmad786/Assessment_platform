FactoryBot.define do
  factory :section do
    sequence(:number, 1)
    title { FFaker::Lorem.words(2).map(&:capitalize).join(' & ') }
    lead { FFaker::Lorem.phrase }
    duration { 5 }
    survey

    trait :representative do
      association(:survey, :representative)
    end

    trait :employee do
      association(:survey, :employee)
    end

    trait :student do
      association(:survey, :student)
    end

    trait :tick do
      after :create do |section, _evaluator|
        create_list(:question, 5, :tick, section: section)
      end
    end

    trait :with_questions do
      after :create do |section, _evaluator|
        response_type = section.survey.representative? ? :progress : :likert
        create_list(:question, 5, response_type, section: section)
      end
    end

    trait :with_answered_questions do
      after(:create) do |section, _evaluator|
        response_type = section.survey.representative? ? :progress : :likert
        FactoryBot.create_list :question, 5, :with_answers, response_type, section: section
      end
    end
  end
end
