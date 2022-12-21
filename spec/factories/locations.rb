FactoryBot.define do
  factory :location do
    name { FFaker::Address.unique.city }
    assessment
    country

    trait :with_temp_rep do
      temp_representative_name { FFaker::Name.name }
      temp_representative_email { FFaker::Internet.email }
    end

    trait :with_representative do
      association :representative, factory: :user
      temp_representative_name { representative.name }
      temp_representative_email { representative.email }
    end
  end
end
