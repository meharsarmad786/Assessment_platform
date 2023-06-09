require 'rails_helper'

RSpec.feature 'Password reset with 2FA', type: :feature do
  let(:old_otp_secret) { 'old_otp_secret' }
  let(:user) { create(:user, otp_secret: old_otp_secret) }
  let(:new_password) { 'pJW7c7s$*&@dKv' }

  scenario 'user resets their password and must also reset 2FA' do
    allow(MixpanelTracker).to receive(:track_sign_in)

    # User requests a password reset
    visit new_user_password_path
    fill_in 'Email', with: user.email
    click_button 'Send me reset password instructions'

    # User receives password reset email with a link containing a reset token
    email = ActionMailer::Base.deliveries.last.to_s
    reset_password_token = email.match(/reset_password_token=([^"]+)/)[1]

    # User follows the password reset link
    visit edit_user_password_path(reset_password_token: reset_password_token)

    # User enters a new password and confirms it
    fill_in 'New password', with: new_password
    fill_in 'Confirm new password', with: new_password
    click_button 'Change my password'

    expect(page).to have_current_path(new_user_session_path)

    user.update_attribute(:confirmed_at, Time.current)

    # User enters their email and new password and submits the form
    fill_in 'Email', with: user.email
    fill_in 'Password', with: new_password
    click_button 'Sign in'

    # User should be redirected to 2FA reset page
    expect(page).to have_current_path(new_otp_secret_path)
  end
end
