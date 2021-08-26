FactoryBot.define do
  factory :survey do
    name { FFaker::Company.name }
    respondent_type { :employee }
    organisation_type { :business }
    demographics_version { :v1_2020 }

    trait :representative do
      respondent_type { :representative }
      demographics_version { nil }
    end

    trait :employee do
      respondent_type { :employee }
    end

    trait :business do
      organisation_type { :business }
    end

    trait :school do
      organisation_type { :school }
    end

    trait :published do
      draft { false }
    end
  end
end
