class SessionsController < Devise::SessionsController
  layout 'rainbow'

  # Override the default to check whether a user has enabled 2FA on their account.
  # If they have, don't log them in until they have given a OTP.
  def create
    self.resource = User.find_by(email: params[:user][:email])

    if resource && resource.otp_enabled?
      totp = ROTP::TOTP.new(
        resource.otp_secret, issuer: 'The GEC'
      )
      # First check the OTP
      last_otp_at = totp.verify(
        params[:otp_attempt], after: resource.last_otp_at, drift_behind: 15
      )
      if last_otp_at
        resource.update(last_otp_at: last_otp_at)
      else
        # Return an error to the user
        redirect_to new_user_session_path, alert: 'The code you provided was invalid!' and return
      end
    end

    self.resource = warden.authenticate!(auth_options)
    set_flash_message!(:notice, :signed_in)
    sign_in(resource_name, resource)
    yield resource if block_given?
    respond_with resource, location: after_sign_in_path_for(resource)
  end

end
