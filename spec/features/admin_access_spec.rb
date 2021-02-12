require 'rails_helper'

RSpec.feature "Admin access", type: :feature do
  let!(:user) { FactoryBot.create :user }

  context 'signing in as an admin' do
    let!(:admin) { FactoryBot.create :admin, :peviously_signed_in }
    
    before do
      sign_in_and_otp admin
      visit admins_users_path
    end

    it 'shows you a list of users' do
      expect(page).to have_content user.email
    end
  end

  context 'signing in as an admin for the first time' do
    let!(:admin) { FactoryBot.create :admin }
    
    before do
      visit new_admin_session_path
    end
    
    it 'sets up OTP and then shows you a list of users' do
      # First login
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      # Then set up the OTP
      # Get the secret from the hidden input field. It's a bit sneaky but easier
      # than scanning the QR code...
      otp_secret = page.find('#otp_secret', visible: false).value
      totp = ROTP::TOTP.new(otp_secret)
      otp = totp.now
      fill_in :otp_attempt, with: otp
      click_button 'Submit'

      expect(page).to have_content user.email
    end
  end
end
