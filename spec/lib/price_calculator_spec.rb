require 'rails_helper'

RSpec.describe 'PriceCalculator', type: :unit do
  let(:expected_prices) do
    [
      { num_of_employees:    5, price: 500 },
      { num_of_employees:    10, price: 500 },
      { num_of_employees:    11, price: 516 },
      { num_of_employees:    99, price: 1_884 },
      { num_of_employees:    100, price: 1_900 },
      { num_of_employees:    101, price: 1_910 },
      { num_of_employees:    500, price: 5_722 },
      { num_of_employees:    999, price: 10_490 },
      { num_of_employees:    1_000, price: 10_500 },
      { num_of_employees:    1_001, price: 10_502 },
      { num_of_employees:    2_500, price: 14_196 },
      { num_of_employees:    5_000, price: 20_357 },
      { num_of_employees:    7_500, price: 26_518 },
      { num_of_employees:    10_000, price: 32_679 },
      { num_of_employees:    12_500, price: 38_839 },
      { num_of_employees:    14_999, price: 44_998 },
      { num_of_employees:    15_000, price: 45_000 },
      { num_of_employees:    15_001, price: 45_000 },
      { num_of_employees:    25_000, price: 45_000 },
      { num_of_employees:    1_00_000, price: 45_000 }
    ]
  end

  it 'returns the correct price' do
    expected_prices.each do |pair|
      num_of_employees = pair[:num_of_employees]
      price = pair[:price] * 100

      calculated_price = PriceCalculator.business_cost(num_of_employees)
      expect(calculated_price).to eq(price), "Price for #{num_of_employees} employees is wrong, should be #{price / 100} but calculator returned #{calculated_price / 100}."
    end
  end
end
