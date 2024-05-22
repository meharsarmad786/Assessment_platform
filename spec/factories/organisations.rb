FactoryBot.define do
  factory :organisation do
    association :owner, :confirmed, factory: :user
    name { FFaker::Company.name }
    permitted_domains { FFaker::Internet.domain_name }
    membership_active_until { 1.year.from_now }
    school_type { 'state_school' }
    wonde_id { nil }
    wonde_enabled { false }
    postcode { nil }
    local_authority_code { nil }

    trait :multi_academy_trust do
      school_type { 'multi_academy_trust' }
    end

    trait :with_student_surveys_enabled do
      student_surveys_enabled_at { Time.current }
    end

    trait :complete_with_info do
      reason_for_signup { FFaker::Company.catch_phrase }
      educational_setting_type { 'Primary' }
      website { 'www.example.com' }
      cluster_chain_or_mat { 'no' }
      student_body_makeup { 'mixed_sex' }
      represented_organisation { FFaker::Company.name }
      owner_is_senior { true }
    end

    trait :with_wonde_enabled do
      wonde_id { FFaker::Guid.guid }
      wonde_enabled { true }
      postcode { FFaker::AddressUK.postcode }
      local_authority_code { FFaker::PhoneNumber.area_code } # 3 digit number
    end
  end
end
