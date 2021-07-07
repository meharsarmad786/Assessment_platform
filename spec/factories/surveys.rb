FactoryBot.define do
  factory :survey do
    name { FFaker::Company.name }
    respondent_type { :employee }
    organisation_type { :business }

    trait :representative do
      respondent_type { :representative }
    end

    trait :school do
      organisation_type { :school }
    end
  end
end
