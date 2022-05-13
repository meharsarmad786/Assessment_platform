class SessionsController < Devise::SessionsController
  include ::Otp::AuthenticationRoutes

  layout 'rainbow'

  def create
    super

    MixpanelTracker.track_sign_in(resource, request.remote_ip)
  end
end
