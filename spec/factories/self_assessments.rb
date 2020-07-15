FactoryBot.define do
  factory :self_assessment do
    association(:user, :confirmed)
  end
end
