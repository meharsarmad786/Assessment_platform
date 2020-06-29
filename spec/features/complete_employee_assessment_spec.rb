require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:section) { FactoryBot.create :section, survey: :employee }
  let!(:submission) { FactoryBot.create :submission, :employee }
  let(:employee_assessment) { submission.assessment }

  it 'cannot view the assessment page unless the user is signed in' do
    visit "/employee_assessments/#{employee_assessment.id}/sections/1"
    expect(page).to have_content 'You need to sign in or sign up before continuing.'
  end

  context 'signed in' do
    let(:user) { submission.assessment.user }

    before do
      sign_in user
    end

    it 'can view the assessment page' do
      visit "/employee_assessments/#{employee_assessment.id}/sections/1"
      expect(page).to have_content 'Employee assessment'
      expect(page).to have_content  section.title
    end
  end
end
