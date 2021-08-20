# Contains helper methods used in the Admin controllers
class Admins::BaseController < ActionController::Base
  # intercom_rails_auto_include is a built in before action in the intercom gem.
  # We want to skip it for admins.
  before_action :authenticate_admin!, :authenticate_with_otp!
  skip_after_action :intercom_rails_auto_include
  layout "admins"
  protect_from_forgery

  def authenticate_with_otp!
    if current_admin.last_otp_at.nil?
      redirect_to new_admins_otp_secret_path
    end

    if current_admin&.should_sign_in_with_2fa?
      redirect_to admins_one_time_password_path
    end
  end
end
