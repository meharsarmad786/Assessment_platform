FactoryBot.define do
  factory :assessment_survey do
    assessment
    survey
    respondent_type { :employee }

    trait :representative do
      respondent_type { :representative }
    end

    trait :employee do
      respondent_type { :employee }
    end

    trait :student do
      respondent_type { :student }
    end
  end
end
