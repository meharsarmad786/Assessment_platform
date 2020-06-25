FactoryBot.define do
  factory :section do
    title { FFaker::Lorem.phrase }
    sequence(:number, 1)
    duration { 5 }
    survey { :representative }

    trait :with_answered_questions do
      after(:create) do |section, evaluator|
        FactoryBot.create_list :question, 5, :with_answers, section: section
      end
    end
  end
end
