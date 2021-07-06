FactoryBot.define do
  factory :respondent_type do
    name { "employee" }
    friendly_id { "employee" }

    trait :rep do
      name { "rep" }
      friendly_id { "rep" }
    end
  end
end
