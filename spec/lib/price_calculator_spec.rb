require 'rails_helper'

RSpec.describe 'PriceCalculator', type: :unit do
  let(:expected_prices) { [
    { num_of_employees: 1, price: 30_000 },
    { num_of_employees: 10, price: 30_000 },
    { num_of_employees: 11, price: 30_300 },
    { num_of_employees: 100, price: 56_800 },
    { num_of_employees: 1_000, price: 325_200 },
    { num_of_employees: 5_000, price: 1_518_000 },
    { num_of_employees: 10_000, price: 3_009_000 },
    { num_of_employees: 14_999, price: 4_499_700 },
    { num_of_employees: 15_000, price: 4_500_000 },
    { num_of_employees: 15_001, price: 4_500_000 },
    { num_of_employees: 25_000, price: 4_500_000 },
  ]}

  it 'returns the correct price' do
    expected_prices.each do |pair|
      num_of_employees = pair[:num_of_employees]
      price = pair[:price]
      expect(PriceCalculator.cost(num_of_employees)).to equal price
    end
  end
end
