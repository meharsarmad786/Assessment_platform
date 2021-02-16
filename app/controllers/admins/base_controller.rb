# Contains helper methods used in the Admin controllers
class Admins::BaseController < ActionController::Base
  def authenticate_with_otp!
    if current_admin&.should_sign_in_with_2fa?
      redirect_to admins_one_time_password_path
    end
  end
end