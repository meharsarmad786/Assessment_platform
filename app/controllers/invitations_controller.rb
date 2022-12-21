class InvitationsController < Devise::InvitationsController
  # Don't try and authenticate someone with OTP whilst they're accepting an
  # invitation.
  skip_before_action :authenticate_with_otp!, only: [:edit, :update]
  layout 'rainbow'

  protected

  # Taken from Devise::InvitationsController, so that we can override the
  # redirect to take the user to the login screen, rather than to the dashboard,
  # if they click a link that's got an invalid token (e.g. if they are the rep
  # for two locations, and they've already accepted the invitation in one email)
  def resource_from_invitation_token
    unless params[:invitation_token] && (self.resource = resource_class.find_by_invitation_token(params[:invitation_token], true))
      set_flash_message(:alert, :invitation_token_invalid) if is_flashing_format?
      redirect_to new_user_session_path
    end
  end

  def after_accept_path_for(resource)
    # This is to track the first login of representatives and permitted viewers
    # when they are confirming their email address through an invitation email

    if resource.representative_for.any?
      MixpanelTracker.track_sign_up(resource, request.remote_ip)
    else
      MixpanelTracker.track_sign_in(resource, request.remote_ip)
    end

    return new_otp_secret_path if resource.viewable_organisation_id

    super
  end
end
