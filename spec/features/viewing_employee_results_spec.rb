require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature do
  context 'if the employees have submitted their responses' do
    let!(:answer) { create(:answer, :progress) }
    let(:user) { answer.submission.result.user }
    let(:assessment) { answer.submission.assessment }
    let(:question) { answer.question }
    let(:employee_answer) { create(:answer, :likert) }
    let(:employee_answer2) { create(:answer, :likert) }

    before do
      # The user has the name 'Cat'
      user.update!(name: "Cat")
      # The user must be the organisation owner.
      assessment.organisation.update(owner: user)
      # The assessment is in the employee assessment state
      assessment.transition_to! :self_assessment_launched
      answer.submission.update(submitted_at: Time.now)
      assessment.transition_to! :self_assessment_closed
      assessment.transition_to! :employee_assessment_launched
      # The employees have submitted their responses
      employee_answer.submission.update!(assessment: assessment, submitted_at: Time.now)
      employee_answer2.submission.update!(assessment: assessment, submitted_at: Time.now)

      sign_in user
      visit '/'
    end

    it 'shows the Close assessement widget' do
      expect(page).to have_content 'Close Assessment'
    end

    it 'closing the assessment takes you to the results' do
      click_link 'Close Assessment'
      expect(page).to have_content "Your employees are finished."
      expect(page).to have_content "Hey #{user.reload.name}"
    end

    it 'the results page has the section and question titles' do
      click_link 'Close Assessment'
      expect(page).to have_content employee_answer.question.title
      expect(page).to have_content employee_answer.question.section.title
      expect(page).to have_content employee_answer2.question.title
      expect(page).to have_content employee_answer2.question.section.title
    end
  end
end
