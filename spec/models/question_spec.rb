require 'rails_helper'

RSpec.describe Question, type: :model do
  let(:required_question) { create :question, :likert }
  let(:optional_question) { create :question, :likert, :optional }

  it 'is valid' do
    expect(build :question, :likert).to be_valid
    expect(build :question, :progress).to be_valid
  end

  describe '.required' do
    #calling the scope
    subject { described_class.required }

    before do
      required_question
      optional_question
    end

    it 'should contain required questions' do
      expect(subject).to include(required_question)
    end

    it 'should not contain optional questions' do
      expect(subject).to_not include(optional_question)
    end
  end

  describe '.not_required' do
    subject { described_class.not_required }

    before do
      required_question
      optional_question
    end

    it 'should not contain required questions' do
      expect(subject).to_not include(required_question)
    end

    it 'should contain optional questions' do
      expect(subject).to include(optional_question)
    end
  end
end