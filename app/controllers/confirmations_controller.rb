class ConfirmationsController < Devise::ConfirmationsController
  layout 'rainbow'

  private

  def after_confirmation_path_for(_resource_name, resource)
    sign_in(resource)

    # This is to track the first login of owners when they are confirming their email address
    MixpanelTracker.track_sign_in(resource, request.remote_ip)

    new_otp_secret_path
  end
end
