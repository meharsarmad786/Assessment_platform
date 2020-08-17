class SessionsController < Devise::SessionsController
  skip_before_action :authenticate_with_otp!
  before_action :authenticate_user!, only: [:one_time_password, :sign_in_with_one_time_password]

  layout 'rainbow'
  
  def one_time_password
  end

  def sign_in_with_one_time_password
    # Not sure why someone that didn't have 2FA would be trying to enter an OTP...
    redirect_to root_path and return unless current_user.otp_enabled?

    totp = ROTP::TOTP.new(
      current_user.otp_secret, issuer: 'The GEC'
    )

    last_otp_at = totp.verify(
      params[:otp_attempt], after: current_user.last_otp_at, drift_behind: 15
    )

    if last_otp_at
      current_user.update(last_otp_at: last_otp_at)
    else
      redirect_to one_time_password_path, alert: 'The code you provided was invalid!' and return
    end
  end
end
