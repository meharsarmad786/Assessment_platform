FactoryBot.define do
  factory :organisation do
    association :owner, :confirmed, :with_otp_enabled, factory: :user

    name { FFaker::Company.name }
    organisation_type { :business }
    permitted_domains { FFaker::Internet.domain_name }
    membership_active_from { Date.today }

    trait :school do
      organisation_type { :school }
    end

    trait :complete_with_info do
      industry { Industry.names.sample }
      reason_for_signup { FFaker::Company.catch_phrase }
    end
  end
end
