require 'rails_helper'

RSpec.describe Recommendation, type: :model do
  context "position cannot be less than 1" do
    let(:new_question) { create :question, :likert }
    it 'is not valid' do
      new_rec = FactoryBot.build :recommendation, question: new_question, position: -1

      expect(new_rec).not_to be_valid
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

  context "question cannot belong to a Self-assessment" do
    let(:new_question) { create :question, :progress }
    it 'is not valid' do
      new_rec = FactoryBot.build :recommendation, question: new_question

      expect(new_rec).not_to be_valid
    end
  end
end
