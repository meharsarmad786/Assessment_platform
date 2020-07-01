FactoryBot.define do
  factory :organisation do
    association :owner, factory: :user

    name { FFaker::Lorem.word }
    industry { FFaker::Lorem.word }
    reason_for_signup { FFaker::Lorem.phrase }
  end
end
