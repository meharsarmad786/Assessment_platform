FactoryBot.define do
  factory :likert_value do
    chosen_option { (0...4).to_a.sample }
  end

  factory :progress_value do
    chosen_option { (0...3).to_a.sample }
  end
end
