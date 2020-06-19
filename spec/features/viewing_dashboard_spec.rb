require 'rails_helper'

RSpec.feature "ViewingDashboard", type: :feature do
  scenario "can visit the dashboard" do
    visit "/"
    expect(page).to have_text "Ready to jump in?"
  end
end
