FactoryBot.define do
  factory :section do
    title { FFaker::Lorem.phrase }
    sequence(:number)
    duration { 5 }
    survey { :representative }
  end
end
