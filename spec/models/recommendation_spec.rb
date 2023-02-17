require 'rails_helper'

RSpec.describe Recommendation, type: :model do
  context 'with a staff likert question' do
    let(:question) { create :question, :likert }
    let(:recommendation) { build :recommendation, question: question, position: -1 }

    it 'position cannot be less than 1' do
      expect(recommendation).not_to be_valid
    end

    describe '#survey_type' do
      it 'is staff' do
        expect(recommendation.survey_type).to eq('staff')
      end
    end

    describe '#copy_to' do
      it 'works' do
        new_question = create :question, :likert
        duplicate = recommendation.copy_to(new_question)

        expect(duplicate.title).to eq(recommendation.title)
        expect(duplicate.question).to eq(new_question)
        expect(duplicate.body.body).to eq(recommendation.body.body)
        expect(recommendation.question).to eq(question)
      end
    end
  end

  context 'with a student likert question' do
    let(:question) { create :question, :student_likert }
    let(:recommendation) { build :recommendation, question: question }

    describe '#survey_type' do
      it 'is student' do
        expect(recommendation.survey_type).to eq('student')
      end
    end
  end

  context 'with a progress question' do
    let(:question) { create :question, :progress }
    let(:recommendation) { build :recommendation, question: question }

    it 'question cannot belong to a Self-assessment' do
      expect(recommendation).not_to be_valid
    end
  end
end
