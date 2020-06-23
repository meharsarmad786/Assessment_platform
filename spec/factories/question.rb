FactoryBot.define do
  factory :question do
    title { FFaker::Lorem.phrase }
    number { 1 }
    response_type { :boolean }

    section
  end
end