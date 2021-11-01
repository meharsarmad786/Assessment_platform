require 'rails_helper'

RSpec.describe 'Requesting demographic data', type: :feature, js: true do
  let(:assessment) { create :assessment, :employee_assessment_processed }

  before do
    sign_in_and_otp assessment.organisation.owner
  end

  it 'can be done from the dashboard and sends the correct email' do
    visit '/'
    Sidekiq::Testing.inline! do
      click_button 'Request demographic data'
      page.accept_alert
      message = <<~MESSAGE.squish
        Your request for the demographic data has been received. You should
        receive a email from the GEC shortly.
      MESSAGE
      expect(page).to have_content(message)
    end

    # Unless the app is running in Production, this email is sent
    # to dev@pixielabs.io
    email = 'dev@pixielabs.io'
    organisation = assessment.organisation
    subject = "#{organisation.name} (#{organisation.id}) has requested their demographic data"
    open_email(email, with_subject: subject)

    email_content = 'Please also let the organisation owner you that you have received this request.'
    expect(current_email).to have_content email_content
  end
end
