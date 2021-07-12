require 'rails_helper'

RSpec.describe Submission, type: :model do
  it 'is valid' do
    expect(build :submission, :representative).to be_valid
    expect(build :submission, :employee).to be_valid
  end

  describe '#has_completed' do
    let(:employee_submission) { create :submission, :employee }
    let(:section) { create :section, :employee_survey }
    let(:question) { create :question, :likert, section: section }
    let(:answer) { create :answer, :likert, question: question, submission: employee_submission }

    subject { employee_submission.has_completed(section) }

    context 'without an optional question' do
      it 'returns true if all answered' do
        answer
        expect(subject).to eq true
      end

      it 'returns false if not answered' do
        question
        expect(subject).to eq false
      end
    end

    context 'with an optional question' do
      let(:optional_question) { create :question, :likert, :optional, section: section }

      it 'returns true if unanswered' do
        answer
        optional_question
        expect(subject).to eq true
      end

      it 'returns true if answered' do
        answer
        create :answer, :likert, question: optional_question, submission: employee_submission
        expect(subject).to eq true
      end
    end
  end
end
