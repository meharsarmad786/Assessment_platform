require 'rails_helper'

RSpec.describe 'PriceCalculator', type: :unit do
  describe '#staff_survey_cost' do
    context 'returns the correct price' do
      number_of_trusts = 3

      it 'if school is a state school' do
        calculated_price = PriceCalculator.staff_survey_cost(number_of_trusts, 'state_school')
        #  price in pennies
        expect(calculated_price).to eq(45000)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.staff_survey_cost(number_of_trusts, 'non_maintained_school')
        #  price in pennies
        expect(calculated_price).to eq(90000)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.staff_survey_cost(number_of_trusts, 'multi_academy_trust')
        #  price in pennies
        expect(calculated_price).to eq(135000)
      end
    end
  end

  describe '#student_survey_cost' do
    context 'returns the correct price' do
      number_of_trusts = 3

      it 'if school is a state school' do
        calculated_price = PriceCalculator.student_survey_cost(number_of_trusts, 'state_school')
        #  price in pennies
        expect(calculated_price).to eq(35000)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.student_survey_cost(number_of_trusts, 'non_maintained_school')
        #  price in pennies
        expect(calculated_price).to eq(35000)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.student_survey_cost(number_of_trusts, 'multi_academy_trust')
        #  price in pennies
        expect(calculated_price).to eq(105000)
      end
    end
  end

  describe '#total_cost' do
    context 'returns the correct price if Student Surveys enabled' do
      number_of_trusts = 3
      student_surveys_enabled = true

      it 'if school is a state school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'state_school', student_surveys_enabled)
        #  price in pennies
        expect(calculated_price).to eq(80000)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'non_maintained_school', student_surveys_enabled)
        #  price in pennies
        expect(calculated_price).to eq(125000)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_enabled)
        #  price in pennies
        expect(calculated_price).to eq(240000)
      end
    end

    context 'returns the correct price if Student Surveys disabled' do
      number_of_trusts = 3
      student_surveys_disabled = false

      it 'if school is a state school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'state_school', student_surveys_disabled)
        #  price in pennies
        expect(calculated_price).to eq(45000)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'non_maintained_school', student_surveys_disabled)
        #  price in pennies
        expect(calculated_price).to eq(90000)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_disabled)
        #  price in pennies
        expect(calculated_price).to eq(135000)
      end
    end
  end
end
