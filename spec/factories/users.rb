FactoryBot.define do
  factory :user do
    email { FFaker::Internet.email }
    # A high min-char ensures we don't hit zxcvbn. Raise this if zxcvbn is 
    # giving you problems.
    password { FFaker::Internet.password(15) }

    trait :confirmed do
      confirmed_at { Time.now }
    end

    trait :with_otp_enabled do
      otp_enabled { true }
      otp_secret { 'somesecretstring' }
      last_otp_at { 1.day.ago }
    end
  end
end
