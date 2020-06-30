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
        response_type = section.representative? ? :boolean : :lickert
        create_list(:question, 5, response_type: response_type, section: section)
      end
    end
  end
end
