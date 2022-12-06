require 'rails_helper'

RSpec.describe 'PriceCalculator', type: :unit do
  context 'returns the correct price' do
    number_of_trusts = 3

    it 'if school is a state school' do
      calculated_price = PriceCalculator.school_cost(number_of_trusts, 'state_school')
      #  price in pennies
      expect(calculated_price).to eq(45000)
    end

    it 'if school is a non maintained school' do
      calculated_price = PriceCalculator.school_cost(number_of_trusts, 'non_maintained_school')
      #  price in pennies
      expect(calculated_price).to eq(90000)
    end


    it 'if school is a multi academy trust' do
      calculated_price = PriceCalculator.school_cost(number_of_trusts, 'multi_academy_trust')
      #  price in pennies
      expect(calculated_price).to eq(135000)
    end
  end
end
