FactoryBot.define do
  factory :organisation do
    association :owner, factory: :user
    name { FFaker::Company.name }
    industry { Industry.names.sample }
    reason_for_signup { FFaker::Company.catch_phrase }
  end
end
