require 'rails_helper'

RSpec.feature "Launching an assessment", type: :feature do
  context 'as a confirmed user' do
    let(:user) { FactoryBot.create :user, :confirmed }

    before do
      sign_in user
      visit new_assessment_path
    end

    it 'works' do
      expect(page).to have_content 'Purchase assessment'
      choose 'location_no'
      choose 'departments_no'
      click_button 'Continue'
      expect(page).to have_content "Let's begin with some information about your organisation"
    end
  end

  context 'not signed in' do
    it 'does not work' do
      visit new_assessment_path
      expect(page).to_not have_content 'Purchase assessment'
      expect(page).to have_content 'You need to sign in'
    end
  end
end
