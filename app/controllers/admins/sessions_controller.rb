# frozen_string_literal: true

class Admins::SessionsController < Devise::SessionsController
  def after_sign_in_path_for(admin)
    # Has the admin set up OTP?
    admin.last_otp_at ? admins_users_url : new_otp_secret_url
  end
end
