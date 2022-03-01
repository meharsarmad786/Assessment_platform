# Module to contain common routes between Admins::SessionsController
# and SessionsController.
module Otp::AuthenticationRoutes
  extend ActiveSupport::Concern

  included do
    skip_before_action :authenticate_with_otp!

    before_action -> { send("authenticate_#{resource_name}!", force: true) }, only: [:one_time_password, :sign_in_with_one_time_password]
  end

  # Show the one time password page to users who have 2FA.
  def one_time_password
    redirect_to new_user_session_path and return unless signed_in_resource

    # Don't show the 'signed in successfully' flash, it's confusing!
    if flash[:notice] == I18n.t('devise.sessions.signed_in')
      flash.delete(:notice)
    end

    render layout: 'rainbow'
  end

  # This doesn't really sign someone in with Devise, it attempts to verify their
  # OTP, and if it's good, we stop asking them for one and let them view the
  # app.
  def sign_in_with_one_time_password
    totp = ROTP::TOTP.new(
      signed_in_resource.otp_secret, issuer: 'The GEC'
    )

    last_otp_at = totp.verify(
      params[:otp_attempt], after: signed_in_resource.last_otp_at, drift_behind: 15
    )

    if last_otp_at
      signed_in_resource.update(last_otp_at: last_otp_at)

      # If the current sign in is for an admin,
      if admin_signed_in?
        # Re-use Devise's successful sign-in notice
        redirect_to admins_users_path, notice: I18n.t('devise.sessions.signed_in')
        return
      end

      # Re-use Devise's successful sign-in notice
      redirect_to root_path, notice: I18n.t('devise.sessions.signed_in')
    else
      if admin_signed_in?
        redirect_to admins_one_time_password_path, alert: 'The code you provided was invalid!'
        return
      end

      redirect_to one_time_password_path, alert: 'The code you provided was invalid!'
    end
  end
end
