# Contains helper methods used in the Admin controllers
class Admins::BaseController < ActionController::Base
  skip_after_action :intercom_rails_auto_include
  protect_from_forgery

  def authenticate_with_otp!
    if current_admin&.should_sign_in_with_2fa?
      redirect_to admins_one_time_password_path
    end
  end
end