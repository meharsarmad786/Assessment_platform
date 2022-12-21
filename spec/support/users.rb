# For all feature tests.
# Signs in the user and then updates the `last_otp_at`.
def sign_in_and_otp(user)
  # Adding an extra visit to try and fix intermittent failures where
  # the test visits /one_time_password and seems to get redirected to sign
  # in. That suggests the sign_in helper isn't working, which might be
  # because it's acting on the wrong Capybara session?
  visit '/'

  sign_in user
  visit '/one_time_password'
  # wait for page to load
  expect(page).to have_content('Please enter a one-time password to continue')
  totp = ROTP::TOTP.new(user.otp_secret)
  otp = totp.now
  fill_in 'otp_attempt', with: otp
  click_button 'Verify'
  # Wait for page to submit
  expect(page).to have_content('Signed in successfully.')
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
