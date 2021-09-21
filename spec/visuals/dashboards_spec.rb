require 'rails_helper'

RSpec.describe 'Dashboards', :js, :visual, type: :feature do
  let!(:organisation) { FactoryBot.create :organisation }
  let(:user) { organisation.owner }
  let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }

  scenario 'when logged out' do
    visit '/'
    expect(page).to have_text 'Ready to jump in?'
    page.percy_snapshot page, name: RSpec.current_example.description
  end

  scenario 'when logged in' do
    sign_in_and_otp user
    visit '/'
    expect(page).to have_text 'Ready to jump in?'
    page.percy_snapshot page, name: RSpec.current_example.description
  end
end
