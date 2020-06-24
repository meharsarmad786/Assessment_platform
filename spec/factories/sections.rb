FactoryBot.define do
  factory :section do
    sequence(:number, 1)
    title { "Section #{number}" }
    duration { 5 }

    trait :representative do
      survey { :representative }
    end

    trait :with_questions do
      after(:create) do |section, evaluator|
        response_type = section.representative? ? :boolean : :lickert
        create_list(:question, 5, response_type: response_type, section: section)
      end
    end
  end
end