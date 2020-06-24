FactoryBot.define do
  factory :user do
    email { FFaker::Internet.email }
    password { FFaker::Internet.password }

    trait :confirmed do
      confirmed_at { Time.now }
    end
  end
end
