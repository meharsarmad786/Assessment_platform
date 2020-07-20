FactoryBot.define do
  factory :organisation do
    association :owner, :confirmed, factory: :user

    trait :complete_with_info do
      name { FFaker::Company.name }
      industry { Industry.names.sample }
      reason_for_signup { FFaker::Company.catch_phrase }
    end
  end
end
