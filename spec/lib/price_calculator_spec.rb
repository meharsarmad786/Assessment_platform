require 'rails_helper'

RSpec.describe 'PriceCalculator', type: :unit do
  describe '#staff_survey_cost' do
    context 'returns the correct price' do
      number_of_trusts = 3

      it 'if school is a state school' do
        calculated_price = PriceCalculator.staff_survey_cost(number_of_trusts, 'state_school')
        #  price in pennies
        expect(calculated_price).to eq(PriceCalculator::SCHOOL_COST)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.staff_survey_cost(number_of_trusts, 'non_maintained_school')
        #  price in pennies
        expect(calculated_price).to eq(PriceCalculator::NON_MAINTAINED_SCHOOL_COST)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.staff_survey_cost(number_of_trusts, 'multi_academy_trust')
        #  price in pennies
        expect(calculated_price).to eq(number_of_trusts * PriceCalculator::SCHOOL_COST)
      end
    end
  end

  describe '#student_survey_cost' do
    context 'returns the correct price' do
      number_of_students = 120

      it 'if school is a state school' do
        calculated_price = PriceCalculator.student_survey_cost('state_school', number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(120_00)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.student_survey_cost('non_maintained_school', number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(240_00)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.student_survey_cost('multi_academy_trust', number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(120_00)
      end
    end
  end

  describe '#total_cost' do
    context 'returns the correct price if Student Surveys enabled' do
      number_of_trusts = 3
      student_surveys_enabled = true
      number_of_students = 120

      it 'if school is a state school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'state_school', student_surveys_enabled, number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(120_00 + PriceCalculator::SCHOOL_COST)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'non_maintained_school', student_surveys_enabled, number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(240_00 + PriceCalculator::NON_MAINTAINED_SCHOOL_COST)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_enabled, number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(120_00 + (number_of_trusts * PriceCalculator::SCHOOL_COST))
      end
    end

    context 'returns the correct price if Student Surveys disabled' do
      number_of_trusts = 3
      student_surveys_enabled = false
      number_of_students = 120

      it 'if school is a state school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'state_school', student_surveys_enabled, number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(PriceCalculator::SCHOOL_COST)
      end

      it 'if school is a non maintained school' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'non_maintained_school', student_surveys_enabled, number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(PriceCalculator::NON_MAINTAINED_SCHOOL_COST)
      end

      it 'if school is a multi academy trust' do
        calculated_price = PriceCalculator.total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_enabled, number_of_students)
        #  price in pennies
        expect(calculated_price).to eq(number_of_trusts * PriceCalculator::SCHOOL_COST)
      end
    end
  end
end
