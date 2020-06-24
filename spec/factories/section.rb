FactoryBot.define do
  factory :section do
    title { FFaker::Lorem.phrase }
    sequence(:number, 1)
    duration { 5 }
    survey { :representative }
  end
end