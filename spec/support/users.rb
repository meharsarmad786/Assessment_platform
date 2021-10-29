# For all feature tests.
# Signs in the user and then updates the `last_otp_at`.
def sign_in_and_otp(user)
  sign_in user
  visit '/one_time_password'
  totp = ROTP::TOTP.new(user.otp_secret)
  otp = totp.now
  fill_in 'otp_attempt', with: otp
  click_button 'Verify'
  # Wait for page to submit
  expect(page).to_not have_button('Verify')
end

# Sets up the otp for a user.
def setup_otp
  otp_secret = page.find('#otp_secret', visible: false).value
  totp = ROTP::TOTP.new(otp_secret)
  otp = totp.now
  fill_in 'otp_attempt', with: otp
  click_button 'Submit'
  # Wait for page to submit
  expect(page).to_not have_button('Submit')
end
