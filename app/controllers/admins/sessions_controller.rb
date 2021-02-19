# frozen_string_literal: true

# Controller to handle Admin signin
class Admins::SessionsController < Devise::SessionsController
  include ::Otp::AuthenticationRoutes

  skip_before_action :authenticate_with_otp!
  before_action :authenticate_admin!, only: [:one_time_password, :sign_in_with_one_time_password]

  def current_resource
    current_admin
  end

  def after_sign_in_path_for(admin)
    # Has the admin set up OTP?
    admin.last_otp_at ? admins_users_url : new_admins_otp_secret_url
  end
end
