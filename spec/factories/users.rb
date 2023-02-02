FactoryBot.define do
  factory :user do
    email { FFaker::Internet.email }
    # A high min-char ensures we don't hit zxcvbn. Raise this if zxcvbn is
    # giving you problems.
    password { FFaker::Internet.password(15) }
    otp_secret { 'somesecretstring' }
    last_otp_at { 1.day.ago }

    trait :confirmed do
      confirmed_at { Time.now }
    end

    trait :representative do
      after(:create) do |user, _|
        assessment = create :assessment, :setting_up
        create :location, assessment: assessment, representative: user
        user.confirm
      end
    end
  end
end
