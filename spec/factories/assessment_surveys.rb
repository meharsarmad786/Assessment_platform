FactoryBot.define do
  factory :assessment_survey do
    assessment
    survey
    respondent_type { :employee }

    trait :representative do
      respondent_type { :representative }
    end
  end
end
