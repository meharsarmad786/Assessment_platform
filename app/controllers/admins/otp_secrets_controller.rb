# Manages setting up 2FA.
class Admins::OtpSecretsController < Admins::BaseController
  include ::Otp::SetUpRoutes
  before_action :authenticate_admin!
  layout 'application'
  private

  def after_create_path
    admins_users_path
  end

  def current_resource
    current_admin
  end
end
