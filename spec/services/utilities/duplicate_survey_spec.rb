require 'rails_helper'

RSpec.describe Utilities::DuplicateSurvey, type: :service do
  let(:why_important) { FFaker::Lorem.phrase }
  let!(:survey) { create(:survey) }
  let!(:section) { create(:section, survey: survey) }
  let!(:question) { create(:question, :likert, :with_answers, section: section, why_important: why_important, old_question: old_question) }
  let!(:old_question) { create(:question, :likert, :with_answers) }
  let!(:recommendation) { create(:recommendation, question: question) }

  subject {
    Utilities::DuplicateSurvey.call(survey.id)
  }

  it 'creates a new survey' do
    expect {
      subject
    }.to change(Survey, :count)
  end

  it 'clones all of the sections' do
    expect {
      subject
    }.to change(Section, :count)
  end

  it 'clones all of the questions' do
    expect {
      subject
    }.to change(Question, :count)
  end

  it 'has a why_important field on it' do
    expect(
      subject.questions.first.why_important
    ).to be_present
  end

  it 'has a why_important field on it' do
    expect(
      subject.questions.first.why_important
    ).to be_present
  end

  it 'clones recomendations of question' do
    expect {
      subject
    }.to change(Recommendation, :count).by(1)
  end

  it 'has a why_important field on it' do
    expect(
      subject.questions.first.recommendations
    ).to be_present
  end
end
