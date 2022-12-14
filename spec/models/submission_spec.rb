require 'rails_helper'

RSpec.describe Submission, type: :model do
  let(:employee_submission) { create :submission, :employee }
  let(:section) { create :section, :school_employee }
  let(:question) { create :question, :likert, section: section }
  let(:answer) { create :answer, :likert, question: question, submission: employee_submission }
  let(:optional_question) { create :question, :likert, :optional, section: section }

  before { section.update(survey: employee_submission.assessment.employee_survey) }

  it 'is valid' do
    expect(build :submission, :representative).to be_valid
    expect(build :submission, :employee).to be_valid
  end

  describe '#has_completed' do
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

  describe '#is_completed?' do
    subject { employee_submission.is_completed? }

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
