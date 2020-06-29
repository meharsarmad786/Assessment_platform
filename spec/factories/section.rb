FactoryBot.define do
  factory :section do
    title { FFaker::Lorem.phrase }
    sequence(:number)
    duration { 5 }
    survey { :representative }

    trait :employee do
      survey { :employee }
    end
  end
end
