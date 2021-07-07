FactoryBot.define do
  factory :self_assessment do
    association(:user, :confirmed)
    respondent_type { :employee }

    trait :representative do
      respondent_type { :representative }
    end
  end
end
