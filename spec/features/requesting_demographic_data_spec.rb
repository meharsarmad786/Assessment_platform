require 'rails_helper'

RSpec.describe 'Requesting demographic data', type: :feature do
  let(:assessment) { create :assessment, :employee_assessment_processed }

  before do
    sign_in_and_otp assessment.organisation.owner
  end

  it 'can be done from the dashboard', js: true do
    visit '/'
    expect(page).to have_content("Request your organisation's demographic data.")
    click_button 'Request demographic data'
    page.accept_alert
    message = <<~MESSAGE.squish
      Your request for the demographic data has been received. You should
      receive a email from the GEC shortly.
    MESSAGE
    expect(page).to have_content(message)
  end
end
