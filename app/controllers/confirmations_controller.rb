class ConfirmationsController < Devise::ConfirmationsController
  layout 'rainbow'

  private

  def after_confirmation_path_for(_resource_name, resource)
    sign_in(resource)
    track_log_in
    new_otp_secret_path
  end

  # This is to track the first login of owners when they are confirming their email address
  def track_log_in
    MixpanelTracker.track_sign_in(resource, request.remote_ip)
  end
end
