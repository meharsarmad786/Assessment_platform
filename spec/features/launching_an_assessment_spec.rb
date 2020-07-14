require 'rails_helper'

RSpec.feature "Launching an assessment", type: :feature do
  context 'as a confirmed user' do
    let(:user) { FactoryBot.create :user, :confirmed }
    let!(:organisation) { FactoryBot.create :organisation, owner: user}
    let!(:assessment) { FactoryBot.create :assessment, organisation: organisation}

    before do
      sign_in user
      visit new_assessments_filter_path
    end

    it 'selecting custom filters takes you to the final check page' do
      expect(page).to have_content 'Purchase assessment'
      choose 'location_no'
      choose 'departments_no'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
    end

    it 'works, and takes you to start a self-assessment' do
      choose 'location_no'
      choose 'departments_no'
      click_button 'Continue'
      click_link 'Launch self assessment'
      expect(page).to have_content "Let's begin with some information about your organisation"
    end
  end

  context 'not signed in' do
    it 'does not work' do
      visit new_assessments_filter_path
      expect(page).to_not have_content 'Purchase assessment'
      expect(page).to have_content 'You need to sign in'
    end
  end
end
