# For all feature tests.
# Signs in the user and then updates the `last_otp_at`.
def sign_in_and_otp(user)
  sign_in user
  user.update(last_otp_at: Time.now)
  visit '/'
end
