FactoryBot.define do
  factory :section do
    sequence(:number, 1)
    title { FFaker::Lorem.words(2).map(&:capitalize).join(' & ') }
    lead { FFaker::Lorem.phrase }
    duration { 5 }
    org_type_enum { :business } # todo remove
    survey_enum { :employee } # todo remove
    survey

    trait :school_representative do
      association(:survey, :school, :representative)
      survey_enum { :representative } # todo remove
      org_type_enum { :school } # todo remove
    end

    trait :business_representative do
      association(:survey, :business, :representative)
      survey_enum { :representative } # todo remove
    end

    trait :school_employee do
      association(:survey, :school, :employee)
      survey_enum { :employee } # todo remove
      org_type_enum { :school } # todo remove
    end

    trait :business_employee do
      association(:survey, :business, :employee)
      survey_enum { :employee } # todo remove
    end

    trait :school do #todo remove
      org_type_enum { :school }
    end

    trait :representative_survey do #todo remove
      survey_enum { :representative }
    end

    trait :employee_survey do #todo remove
      survey_enum { :employee }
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
