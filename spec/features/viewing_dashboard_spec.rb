require 'rails_helper'

RSpec.feature 'ViewingDashboard', type: :feature do
  context 'as a logged out user' do
    scenario 'can visit the dashboard' do
      visit '/'
      expect(page).to have_text 'Ready to jump in?'
      expect(page).to have_text "When you're ready, become a member and we'll help you get started with a Self Assessment"
      expect(page).to have_link 'Start Membership'
      expect(page).to_not have_link 'GEC library'
      # Test that we're getting the resource data from Dato CMS; this could break
      # if anyone changes the content in there.
      expect(page).to have_text 'Category-1 Dashboard - Education resource'
      expect(page).to_not have_link 'Sign Out'
    end
  end

  context 'as a logged in user' do
    let(:user) { create(:user, :confirmed) }
    let!(:organisation) { FactoryBot.create :organisation, owner: user }
    let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }

    before do
      sign_in_and_otp user
      visit '/'
    end

    scenario 'you can visit the dashboard' do
      expect(page).to have_text 'Ready to jump in?'
      expect(page).to_not have_text "When you're ready, become a member and we'll help you get started with a Self Assessment"
      expect(page).to_not have_link 'Start Membership'
      expect(page).to_not have_link 'GEC library'
    end

    scenario 'you can sign out from the dashboard' do
      click_link 'Sign Out', match: :first
      expect(page).to have_text "When you're ready, become a member and we'll help you get started with a Self Assessment"
    end
  end
end
