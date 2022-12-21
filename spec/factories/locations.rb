FactoryBot.define do
  factory :location do
    # sequencing to try and prevent the randomly failing
    # "Name has already been taken" errors with this factory
    sequence :name do |n|
      "#{FFaker::Address.unique.city} #{n}"
    end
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
