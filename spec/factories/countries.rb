FactoryBot.define do
  factory :country do
    name { FFaker::Address.unique.country }
    hidden_demographics { [] }
  end
end
