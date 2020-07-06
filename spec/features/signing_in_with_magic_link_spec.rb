require 'rails_helper'

RSpec.describe 'Signing in with a magic link' do
  # So we can load the first section of the questionnaire.
  let!(:section) { FactoryBot.create :section, survey: :employee }

  let(:assessment) { create(:assessment) }
  let(:organisation) { assessment.organisation }
  let(:domain) { organisation.domain }

  context 'with a work email' do
    let(:email) { FFaker::Internet.email.gsub(/@.+$/, "@#{domain}") }

    it 'works' do
      visit new_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      open_email(email)
      visit_in_email('Sign in to the GEC')
      expect(page).to have_text("You have been invited by your company")
      click_link "Let's do this!"
      # Make sure we're on an assessment
      expect(page).to have_button('Continue')
    end
  end

  context 'with some other email' do
    let(:email) { FFaker::Internet.email.gsub(/@.+$/, '@some.other.email') }

    it 'shows an error' do
      visit new_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      expect(page).to have_text("Sorry, your email address does not match")
      # This isn't the _greatest_ way of testing an email isn't sent, but
      # I think it'll do for now, as this is just a safety check.
      expect {
        open_email email
      }.to raise_error(EmailSpec::CouldNotFindEmailError)
    end
  end

end
