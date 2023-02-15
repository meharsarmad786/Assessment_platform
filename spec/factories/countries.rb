FactoryBot.define do
  factory :country do
    # To avoid FFaker::UniqueUtils::RetryLimitExceeded
    # when previously using FFaker::Address.unique.country
    sequence(:name) { |n| FFaker::Address.country + n.to_s }
    hidden_demographics { [] }
  end
end
