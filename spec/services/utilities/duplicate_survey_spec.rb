require 'rails_helper'

RSpec.describe Utilities::DuplicateSurvey, type: :service do
  let!(:survey) { create(:survey) }
  let!(:section) { create(:section, survey: survey) }
  let!(:question) { create(:question, :likert, :with_answers, section: section, why_important: FFaker::Lorem.phrase) }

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

  it 'clones why_important field of question' do
    expect {
      subject
    }.to change(ActionText::RichText, :count).by(1)
  end

  it 'has a why_important field on it' do
    expect(
      subject.questions.first.why_important
    ).to be_present
  end
end
