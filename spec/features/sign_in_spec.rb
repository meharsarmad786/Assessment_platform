require 'rails_helper'

RSpec.describe 'Signin', type: :feature do
  include ActiveSupport::Testing::TimeHelpers

  let!(:assessment) { create :assessment }
  let(:user) { assessment.organisation.owner }

  it 'works' do
    visit '/'
    click_link 'Sign In', match: :first
    expect(page).to have_content 'Welcome'
    expect(page).to have_content 'Please sign in'
    fill_in 'user_email', with: user.email
    fill_in 'user_password', with: user.password
    click_button 'Sign in'
    expect(page).to have_content 'Please enter a one-time password'
  end

  it 'tracks a sign in event with Mixpanel' do
    visit '/'
    click_link 'Sign In', match: :first
    expect(page).to have_content 'Welcome'
    expect(page).to have_content 'Please sign in'
    fill_in 'user_email', with: user.email
    fill_in 'user_password', with: user.password
    expect { click_button 'Sign in' }.to change {
      $tracker_log.length
    }.by 4
  end

  context 'with no recent one-time password' do
    before do
      user.update(last_otp_at: 7.days.ago.to_i)
      visit '/'
      click_link 'Sign In', match: :first
      expect(page).to have_content 'Welcome'
      expect(page).to have_content 'Please sign in'
      fill_in 'user_email', with: user.email
      fill_in 'user_password', with: user.password
      click_button 'Sign in'
    end

    it 'asks for a one-time password' do
      expect(page).to_not have_content 'Signed in successfully'
      expect(page).to have_content 'Please enter a one-time password'
    end

    it 'can log in with a one-time password' do
      totp = ROTP::TOTP.new(user.otp_secret)
      otp = totp.now
      fill_in 'otp_attempt', with: otp
      click_button 'Verify'
      expect(page).to have_content 'Signed in successfully'
      expect(page).to have_content 'Your Dashboard'
    end

    context 'providing an incorrect one-time password' do
      it 'does not work' do
        fill_in 'otp_attempt', with: 'wrong_otp'
        click_button 'Verify'
        expect(page).to have_content 'Please enter a one-time password'
        expect(page).to have_content 'The code you provided was invalid'
      end
    end
  end

  context 'if you sign in twice' do
    it 'you are asked to OTP both times' do
      # Devise login
      visit '/'
      click_link 'Sign In', match: :first
      expect(page).to have_content 'Welcome'
      expect(page).to have_content 'Please sign in'
      fill_in 'user_email', with: user.email
      fill_in 'user_password', with: user.password
      click_button 'Sign in'

      # OTP login
      totp = ROTP::TOTP.new(user.otp_secret)
      otp = totp.now
      fill_in 'otp_attempt', with: otp
      click_button 'Verify'

      # Sign out
      click_link 'Sign Out', match: :first

      travel 60.seconds do
        # Devise login
        click_link 'Sign In', match: :first
        expect(page).to have_content 'Welcome'
        expect(page).to have_content 'Please sign in'
        fill_in 'user_email', with: user.email
        fill_in 'user_password', with: user.password
        click_button 'Sign in'

        # OTP login
        totp = ROTP::TOTP.new(user.otp_secret)
        otp = totp.now
        fill_in 'otp_attempt', with: otp
        click_button 'Verify'

        expect(page).to have_content 'Signed in successfully'
        expect(page).to have_content 'Your Dashboard'
      end
    end
  end
end
