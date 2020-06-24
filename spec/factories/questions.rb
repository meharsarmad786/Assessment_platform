FactoryBot.define do
  factory :question do
    sequence(:number)
    title { "Question title" }
    response_type { :lickert }
    association :section
  end
end