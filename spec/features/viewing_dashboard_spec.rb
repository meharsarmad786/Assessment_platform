require 'rails_helper'

RSpec.feature "ViewingDashboard", type: :feature do
  scenario "can visit the dashboard" do
    visit "/"
    expect(page).to have_text "Ready to jump in?"
  end

  context 'as a logged in user' do
    let(:user) { create(:user, :confirmed) }

    scenario 'you can visit the dashboard' do
      sign_in user
      visit '/'
      expect(page).to have_text "Ready to jump in?"
    end

  end
end
