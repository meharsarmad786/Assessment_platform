FactoryBot.define do
  factory :self_assessment do
    association(:user, :confirmed)
    gender_pay_gap  { 10 }
    female_led { true }
    equal_leadership { true }
    equal_management { true }
  end
end
