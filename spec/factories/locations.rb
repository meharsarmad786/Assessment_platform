FactoryBot.define do
  factory :location do
    name { FFaker::Address.city }
    organisation

    trait :with_temp_rep do
      temp_representative_name { FFaker::Name.name }
      temp_representative_email { FFaker::Internet.email }
    end
  end
end
