FactoryBot.define do
  factory :survey do
    name { FFaker::Company.name }
    respondent_type { :employee }
    organisation_type { :school }
    demographics_version { :v1 }

    trait :representative do
      respondent_type { :representative }
      demographics_version { nil }
    end

    trait :employee do
      respondent_type { :employee }
    end

    trait :published do
      draft { false }
    end
  end
end
