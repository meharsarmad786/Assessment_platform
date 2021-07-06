FactoryBot.define do
  factory :survey do
    name { FFaker::Company.name }
    organisation_type
    respondent_type
  end
end
