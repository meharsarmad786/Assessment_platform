# Directs behaviour for creating a magic link which employees can use to
# complete their assessment.
class LibraryMagicLinksController < ApplicationController
  include ::MagicLinks::Sending
  before_action :find_organisation!, :ensure_membership_valid!, :redirect_logged_in_user!
  before_action :redirect_existing_user!, only: :create
  layout 'rainbow'

  def new; end

  def create
    error_message = 'You need an organisational email address in order to access the library'

    send_email(
      mailer_method: :library_magic_link,
      not_permitted_error: error_message
    )
  end

  private

  def redirect_logged_in_user!
    if current_user.present? || current_employee.present?
      flash[:notice] = 'You are already signed in.'
      redirect_to resources_path
    end
  end

  def redirect_existing_user!
    if User.where(email: params[:email]).exists?
      flash[:notice] = 'Please sign in with your email and password.'
      # NOTE: This hardly ever works because users are forced to go through OTP
      # login after email + password login. But on off chance that the user
      # literally just signed out, < 30 seconds, we can take them to the
      # resources_path after sign in.
      store_location_for(:user, resources_path)
      redirect_to new_user_session_path
    end
  end

  def find_organisation!
    @organisation = Organisation.find params[:organisation_id]
  end

  def ensure_membership_valid!
    unless @organisation.membership_active_until > Time.now
      redirect_to root_path, alert: 'Sorry, to access the Library you must have a valid membership.'
    end
  end
end
