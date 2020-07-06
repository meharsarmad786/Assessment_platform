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

end
