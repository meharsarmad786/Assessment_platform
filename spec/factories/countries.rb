FactoryBot.define do
  factory :country do
    name { FFaker::Address.country }
    hidden_demographics { [] }
  end
end
