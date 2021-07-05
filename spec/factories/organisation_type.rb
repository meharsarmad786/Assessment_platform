FactoryBot.define do
  factory :organisation_type do
    name { "business" }
    friendly_id { "business" }

    trait :education do
      name { "education" }
      friendly_id { "education" }
    end
  end
end
