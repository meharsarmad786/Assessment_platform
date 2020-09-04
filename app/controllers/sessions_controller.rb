class SessionsController < Devise::SessionsController
  skip_before_action :authenticate_with_otp!
  before_action :authenticate_user!, only: [:one_time_password, :sign_in_with_one_time_password]

  layout 'rainbow'
  
  # Show the one time password page to users who have 2FA.
  def one_time_password
    redirect_to new_user_session_path and return unless current_user

    # Don't show the 'signed in successfully' flash, it's confusing!
    if flash[:notice] == I18n.t('devise.sessions.signed_in')
      flash.delete(:notice)
    end
  end

  # This doesn't really sign someone in with Devise, it attempts to verify their
  # OTP, and if it's good, we stop asking them for one and let them view the
  # app.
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
      # NOTE: last_otp_at is only precise to 30 seconds. We need greater
      # precision because we compare last_otp_at to current_sign_in_at elsewhere.
      # This is why I've used `Time.now.to_i`.
      current_user.update(last_otp_at: Time.now.to_i)
      # Re-use Devise's successful sign-in notice
      redirect_to root_path, notice: I18n.t('devise.sessions.signed_in')
    else
      redirect_to one_time_password_path, alert: 'The code you provided was invalid!'
    end
  end
end
