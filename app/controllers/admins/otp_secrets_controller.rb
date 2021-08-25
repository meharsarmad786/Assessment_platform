# Manages setting up 2FA.
class Admins::OtpSecretsController < Admins::BaseController
  include ::Otp::SetUpRoutes
  before_action :authenticate_admin!
  skip_before_action :authenticate_with_otp!
  layout 'application'

  private

  def after_create_path
    admins_users_path
  end

  def current_resource
    current_admin
  end
end
