FactoryBot.define do
  factory :survey do
    name { FFaker::Company.name }
    survey_type { 'business_ea'}
    respondent_type { :employee }
    organisation_type { :business }

    trait :representative do
      respondent_type { :representative }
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
  end
end
