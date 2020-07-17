class InvitationsController < Devise::InvitationsController

  protected

  # Taken from Devise::InvitationsController, so that we can override the
  # redirect to take the user to the login screen, rather than to the dashboard.
  def resource_from_invitation_token
    unless params[:invitation_token] && self.resource = resource_class.find_by_invitation_token(params[:invitation_token], true)
      set_flash_message(:alert, :invitation_token_invalid) if is_flashing_format?
      redirect_to new_user_session_path 
    end
  end
end
