FactoryBot.define do
  factory :likert_value do
    sequence(:chosen_option) { |n| n % 4 }
  end

  factory :progress_value do
    sequence(:chosen_option) { |n| n % 4 }
  end
end
