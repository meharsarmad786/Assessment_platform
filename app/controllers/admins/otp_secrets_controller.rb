# Manages setting up 2FA.
class Admins::OtpSecretsController < ApplicationController
  include ::Otp::SetUpRoutes
  skip_before_action :authenticate_with_otp!

  private

  def after_create_path
    admins_users_path
  end

  def current_resource
    current_admin
  end
end
