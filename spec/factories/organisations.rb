FactoryBot.define do
  factory :organisation do
    association :owner, :confirmed, factory: :user
    #TODO: once business has been removed,  default type will be changed to school

    name { FFaker::Company.name }
    organisation_type { :business }
    permitted_domains { FFaker::Internet.domain_name }
    membership_active_until { 1.year.from_now }

    trait :school do
      organisation_type { :school }
    end

    #TODO delete and make complete_with_info2 the only one, but to prevent even more tests from breaking, will have both until
    # business is completely removed from app
    trait :complete_with_info do
      industry { Industry.names.sample }
      reason_for_signup { FFaker::Company.catch_phrase }
    end

    trait :complete_with_info2 do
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
