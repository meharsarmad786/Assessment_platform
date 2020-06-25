FactoryBot.define do
  factory :answer do
    question
    self_assessment
    answer_value { (1...3).to_a.sample }
  end
end
