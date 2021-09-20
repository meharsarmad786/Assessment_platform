FactoryBot.define do
  factory :action_plan_item do
    title { FFaker::Lorem.phrase }
    category { FFaker::Lorem.word }
    description { FFaker::Lorem.paragraph }

    organisation
  end
end