require 'rails_helper'

RSpec.describe 'Requesting student surveys', type: :feature, js: true do
  let(:assessment) { create :assessment, :employee_assessment_launched }

  before do
    sign_in_and_otp assessment.organisation.owner
  end

  it 'can be done clicking a link in the top nav and can send an email' do
    resize_to 1920, 1200 do
      visit '/'

      perform_enqueued_jobs do
        page.find('a', class: 'test-student-surveys').click
        page.accept_alert
        message = 'Thanks for registering your interest in student surveys. One of our team will be in touch soon!'
        expect(page).to have_content(message)
      end

      # Unless the app is running in Production, this email is sent
      # to dev@pixielabs.io
      email = 'dev@pixielabs.io'
      organisation = assessment.organisation
      subject = "#{organisation.name} is interested in purchasing student surveys"

      open_email(email, with_subject: subject)

      email_content = "#{organisation.name} is interested in purchasing student surveys to add to their existing staff survey description. Please reach out to #{organisation.owner.email} for more information."

      expect(current_email).to have_content email_content
    end
  end
end
