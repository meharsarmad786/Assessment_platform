FactoryBot.define do
  factory :admin do
    email { FFaker::Internet.email }
    # A high min-char ensures we don't hit zxcvbn. Raise this if zxcvbn is 
    # giving you problems.
    password { FFaker::Internet.password(15) }

    otp_secret { 'somesecretstring' }

    trait :previously_signed_in do
      last_otp_at { 1.day.ago }
    end
  end
end
