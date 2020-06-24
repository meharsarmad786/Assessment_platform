require 'rails_helper'

RSpec.feature 'UndertakeSelfAssessment', type: :feature do
  context 'without signing in' do
    scenario 'cannot launch a self assessment' do
      visit '/self_assessments/new'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
      expect(page).not_to have_content 'Launch self assessment'
    end
  end

  context 'if the user is signed in' do 
    let!(:user) { FactoryBot.create(:user) }
    before do
      sign_in user
      # We reset FactoryBot before each test so that the section.number
      # always start from 1.
      FactoryBot.reload
    end
    
    scenario 'can launch a self assessment' do
      visit '/self_assessments/new'
      click_button 'Launch self assessment'
      expect(page).to have_content(section.title)
      expect(page).to have_content('Yes')
      expect(page).to have_content('In progress')
      expect(page).to have_content('No') 
      expect(page).to have_content("Don't know")
    end

    let!(:self_assessment) {FactoryBot.create(:self_assessment, user: user)}
    let!(:section) { FactoryBot.create(:section)}
    let!(:question) { FactoryBot.create(:question, section: section)}
    let!(:question2) { FactoryBot.create(:question, section: section)}
    let!(:section2) { FactoryBot.create(:section)}
    let!(:question3) { FactoryBot.create(:question, section: section2)}
    
    context "if the user doesn't complete the form" do
      scenario 'the user is prompted to complete the form' do
        visit "/self_assessments/#{self_assessment.id}/sections/#{section.number}"
        click_button 'Next'
        expect(page).to have_current_path("/self_assessments/#{self_assessment.id}/sections/#{section.number}")
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context "if the user partially completes the form" do
      scenario 'the user is prompted to complete the form' do
        visit "/self_assessments/#{self_assessment.id}/sections/#{section.number}"
        page.choose("answers_#{question.id}_answer_value_yes")
        click_button 'Next'
        expect(page).to have_current_path("/self_assessments/#{self_assessment.id}/sections/#{section.number}")
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context 'if the user completes the form' do
      scenario 'they are taken to the next section' do
        visit '/self_assessments/new'
        click_button 'Launch self assessment'
        page.choose("answers_#{question.id}_answer_value_yes")
        page.choose("answers_#{question2.id}_answer_value_yes")
        click_button 'Next'
        expect(page).to have_current_path("/self_assessments/#{self_assessment.id + 1}/sections/#{section2.number}")
      end
    end

    context 'if the user completes the self-assessement' do
      scenario 'they are taken to the dashboard and shown a thank you message' do
        visit '/self_assessments/new'
        click_button 'Launch self assessment'
        page.choose("answers_#{question.id}_answer_value_yes")
        page.choose("answers_#{question2.id}_answer_value_yes")
        click_button 'Next'
        page.choose("answers_#{question3.id}_answer_value_yes")
        click_button 'Submit Assessment'
        expect(page).to have_content 'Thank you for completing your self-assessment'
        expect(page).to have_current_path root_path
      end
    end
  end
end
