FactoryBot.define do
  factory :survey do
    name { FFaker::Company.name }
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

    trait :published do
      draft { false }
    end
  end
end
