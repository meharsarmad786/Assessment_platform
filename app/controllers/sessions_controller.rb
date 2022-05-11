class SessionsController < Devise::SessionsController
  include ::Otp::AuthenticationRoutes

  layout 'rainbow'

  def create
    super
    track_log_in(resource)
  end

  private

  def track_log_in(user)
    MixpanelTracker.track_sign_in(user, request.remote_ip)
  end
end
