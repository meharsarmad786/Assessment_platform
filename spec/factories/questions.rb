FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    sequence(:number, 1)
    response_type { :likert }
    association :section
  end
end
