require 'rails_helper'

RSpec.describe Recommendation, type: :model do
  context "position cannot be less than 1" do
    let(:new_question) { create :question, :likert }
    it 'is not valid' do
      new_rec = FactoryBot.build :recommendation, question: new_question, position: -1

      expect(new_rec).not_to be_valid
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
