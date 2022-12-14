FactoryBot.define do
  factory :organisation do
    association :owner, :confirmed, factory: :user
    name { FFaker::Company.name }
    organisation_type { :school }
    permitted_domains { FFaker::Internet.domain_name }
    membership_active_until { 1.year.from_now }

    trait :complete_with_info do
      reason_for_signup  { FFaker::Company.catch_phrase }
      urn { '1234' }
      educational_setting_type { 'Primary' }
      website { 'www.example.com' }
      cluster_chain_or_mat { 'no' }
      student_body_makeup { 'mixed_sex' }
      represented_organisation { FFaker::Company.name }
      owner_is_senior { true }
    end
  end
end
