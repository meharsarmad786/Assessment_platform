require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature do

  context 'with an answer in the DB' do
    let!(:answer) { create(:answer, :progress) }
    let(:user) { answer.submission.result.user }
    let(:assessment) { answer.submission.assessment }
    let(:question) { answer.question }
    let(:employee_answer) { create(:answer, :likert) }
    let(:employee_answer2) { create(:answer, :likert) }

    context 'if the user is signed in' do
      before do
        # The user must be the organisation owner.
        assessment.organisation.update(owner: user)
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :employee_assessment_launched
        employee_answer.submission.update!(assessment: assessment)
        employee_answer2.submission.update!(assessment: assessment)
        user.update!(name: "Cat")
        sign_in user
      end

      context 'if the user has completed their submission' do
        before do
          answer.submission.update(submitted_at: Time.now)
          employee_answer.submission.update(submitted_at: Time.now)
          employee_answer2.submission.update(submitted_at: Time.now)

          visit '/'
        end

        it 'shows the Close assessement widget' do
          expect(page).to have_content 'Close Assessment'
        end

        it 'closing the assessment takes you to the results' do
          click_button 'Close Assessment'
          expect(page).to have_content "Your employees are finished."
          expect(page).to have_content "Hey #{user.reload.name}"
        end

        it 'the results page has the section and question titles' do
          click_button 'Close Assessment'
          expect(page).to have_content employee_answer.question.title
          expect(page).to have_content employee_answer.question.section.title
          expect(page).to have_content employee_answer2.question.title
          expect(page).to have_content employee_answer2.question.section.title
        end
      end
    end
  end
end
