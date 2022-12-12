FactoryBot.define do
  factory :section do
    sequence(:number, 1)
    title { FFaker::Lorem.words(2).map(&:capitalize).join(' & ') }
    lead { FFaker::Lorem.phrase }
    duration { 5 }
    survey

    #TODO: remove business_representative and business_employee from code 

    # Old traits for compatibility
    trait :employee_survey do
      association(:survey, :business, :employee)
    end

    trait :school_representative do
      association(:survey, :school, :representative)
    end

    trait :business_representative do
      association(:survey, :business, :representative)
    end

    trait :school_employee do
      association(:survey, :school, :employee)
    end

    trait :business_employee do
      association(:survey, :business, :employee)
    end

    trait :tick do
      after :create do |section, evaluator|
        create_list(:question, 5, :tick, section: section)
      end
    end

    trait :with_questions do
      after :create do |section, evaluator|
        response_type = section.survey.representative? ? :progress : :likert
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
