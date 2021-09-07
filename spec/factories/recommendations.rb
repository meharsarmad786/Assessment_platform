FactoryBot.define do
  factory :recommendation do
    question
    title { FFaker::Lorem.sentence }
    body { FFaker::Lorem.paragraph }
    category { Recommendation.categories.keys.sample }
    sequence :position
  end
end
