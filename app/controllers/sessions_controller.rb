class SessionsController < Devise::SessionsController
  layout 'rainbow'

  # Override the default to check whether a user has enabled 2FA on their account.
  # If they have, don't log them in until they have given a OTP.
  def create
  end
end
