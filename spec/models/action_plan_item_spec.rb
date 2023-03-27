require 'rails_helper'

RSpec.describe ActionPlanItem, type: :model do
  let(:user) { FactoryBot.build(:user) }
  let(:action_plan_item) { FactoryBot.build(:action_plan_item, created_by: user) }

  describe '#creator' do
    it 'returns the name of the user that created it' do
      expect(action_plan_item.creator).to eq(user.name)
    end
  end

  describe '#survey_type' do
    context 'without a recommendation' do
      it 'returns nil' do
        expect(action_plan_item.survey_type).to be_nil
      end
    end

    context 'with a recommendation from a staff question' do
      let(:question) { FactoryBot.create(:question, :likert) }
      let(:recommendation) { FactoryBot.build(:recommendation, question: question) }
      let(:action_plan_item) { FactoryBot.build(:action_plan_item, recommendation: recommendation) }

      it 'returns staff' do
        expect(action_plan_item.survey_type).to eq('staff')
      end
    end

    context 'with a recommendation from a student question' do
      let(:question) { FactoryBot.create(:question, :student_likert) }
      let(:recommendation) { FactoryBot.build(:recommendation, question: question) }
      let(:action_plan_item) { FactoryBot.build(:action_plan_item, recommendation: recommendation) }

      it 'returns student' do
        expect(action_plan_item.survey_type).to eq('student')
      end
    end
  end
end
