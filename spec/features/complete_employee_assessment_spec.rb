require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:section) { FactoryBot.create :section, survey: :employee }
  let!(:submission) { FactoryBot.create :submission, :employee }
  let(:employee_assessment) { submission.assessment }

  context 'if the user is signed in' do 
    let!(:user) { FactoryBot.create :user, :confirmed }
    let!(:section) { FactoryBot.create(:section, :employee, :with_questions, number: 1)}
    let!(:section_2) { FactoryBot.create(:section, :employee, :with_questions, number: 2)}
 
    before do
      sign_in user
      # TODO: This way in will go away one day.
      visit '/'
      click_link 'Employee assessment'
    end
    
    context "if the user doesn't complete the form" do
      scenario 'the user is prompted to complete the form' do
        click_button 'Continue'
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context "if the user partially completes the form" do
      scenario 'the user is prompted to complete the form' do
        expect(page).to have_content section.questions.first.title
        page.choose("answers_#{section.questions.first.id}_agree")
        click_button 'Continue'
        expect(page).to have_content section.questions.first.title
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context 'if the user completes the form' do
      scenario 'they are taken to the next section' do
        page.choose("answers_#{section.questions.first.id}_agree")
        page.choose("answers_#{section.questions.second.id}_agree")
        page.choose("answers_#{section.questions.third.id}_agree")
        page.choose("answers_#{section.questions.fourth.id}_agree")
        page.choose("answers_#{section.questions.fifth.id}_agree")
        click_button 'Continue'
        expect(page).to have_content(section_2.title)
        expect(page).to have_content(section_2.questions.first.title)
      end
    end

    # TODO: What about when they complete it? (not this story).
  end
end
