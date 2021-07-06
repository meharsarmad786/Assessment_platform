FactoryBot.define do
  factory :assessment_survey do
    assessment
    survey
    respondent_type { survey.respondent_type }
  end
end
