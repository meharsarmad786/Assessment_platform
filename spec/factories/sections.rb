FactoryBot.define do
  factory :section do
    sequence(:number, 1)
    title { FFaker::Lorem.words(2).map(&:capitalize).join(' & ') }
    lead { FFaker::Lorem.phrase }
    duration { 5 }
    organisation_type { :business }
    survey

    trait :school do
      organisation_type { :school }
    end

    trait :representative_survey do
      survey_enum { :representative }
      survey
    end

    trait :employee_survey do
      survey_enum { :employee }
      survey
    end

    trait :tick do
      after :create do |section, evaluator|
        create_list(:question, 5, :tick, section: section)
      end
    end


    trait :with_questions do
      after :create do |section, evaluator|
        response_type = section.representative? ? :progress : :likert
        create_list(:question, 5, response_type, section: section)
      end
    end

    trait :with_answered_questions do
      after(:create) do |section, evaluator|
        FactoryBot.create_list :question, 5, :with_answers, :progress, section: section
      end
    end
  end
end
