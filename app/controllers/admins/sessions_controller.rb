# frozen_string_literal: true

# Controller to handle Admin signin
class Admins::SessionsController < Devise::SessionsController
  include ::Otp::AuthenticationRoutes

  def after_sign_in_path_for(admin)
    # Has the admin set up OTP?
    admin.last_otp_at ? admins_users_url : new_admins_otp_secret_url
  end
end
