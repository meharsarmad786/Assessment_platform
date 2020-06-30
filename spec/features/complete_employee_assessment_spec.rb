require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:section) { FactoryBot.create :section, survey: :employee }
  let!(:submission) { FactoryBot.create :submission, :employee }
  let(:employee_assessment) { submission.assessment }

  context 'if the user is signed in' do 
    let!(:user) { FactoryBot.create :user, :confirmed }
    let!(:section) { FactoryBot.create(:section, :employee, number: 1)}
    let!(:question) { FactoryBot.create(:question, section: section)}
    let!(:question2) { FactoryBot.create(:question, section: section)}
    let!(:section2) { FactoryBot.create(:section, :employee, number: 2)}
    let!(:question3) { FactoryBot.create(:question, section: section2)}
 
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
        expect(page).to have_content question.title
        page.choose("answers_#{question.id}_agree")
        click_button 'Continue'
        expect(page).to have_content question.title
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context 'if the user completes the form' do
      scenario 'they are taken to the next section' do
        page.choose("answers_#{question.id}_agree")
        page.choose("answers_#{question2.id}_agree")
        click_button 'Continue'
        expect(page).to have_content(question3.title)
        expect(page).to have_content(section2.title)
      end
    end

    # TODO: What about when they complete it? (not this story).
  end
end
