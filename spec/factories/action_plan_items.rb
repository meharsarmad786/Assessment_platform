FactoryBot.define do
  factory :action_plan_item do
    title { FFaker::Lorem.phrase }
    category { ActionPlanItem.categories.keys.sample }
    description { FFaker::Lorem.paragraph }
    notes { FFaker::Lorem.paragraph }
    severity { ActionPlanItem.severities.keys.sample }

    association :created_by, factory: :user
    organisation
  end
end
