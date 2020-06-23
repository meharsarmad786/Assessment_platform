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
      sign_in_user(user)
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
    
    context "if the user doesn't complete the form" do
      scenario 'the user is prompted to complete the form' do
        visit "/self_assessments/#{self_assessment.id}/sections/#{section.number}"
        click_button 'Next'
        expect(page).to have_current_path("/self_assessments/#{self_assessment.id}/sections/#{section.number}")
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context 'if the user does complete the form' do
      scenario 'the user is prompted to complete the form' do
        visit '/self_assessments/new'
        click_button 'Launch self assessment'
        page.all('label', value: "Yes").each do |el|
          puts el.text
        end
        click_button 'Next'
        expect(page).to have_current_path('/self_assessments/1/sections/2')
      end
    end
  end
end
