# Manages setting up 2FA.
class OtpSecretsController < ApplicationController
  include ::Otp::SetUpRoutes
  skip_before_action :authenticate_with_otp!
  before_action :authenticate_user!
  before_action :two_factor_auth_enabled?
  before_action :set_organisation!

  def new
    # Call the #new method in the Otp::SetUpRoutes module
    super
  end

  def create
    # We need this to render :new, if there is an error
    @organisation_type = @organisation.organisation_type
    # Call the #create method in the Otp::SetUpRoutes module
    super
  end

  private

  def two_factor_auth_enabled?
    redirect_to after_create_path if current_user.last_otp_at.present?
  end

  # Decide where to go once 2FA is enabled. If the assessment is a business,
  # go to the custom filters part of the signup journey (Assessments#edit), or if
  # it's a school go straight to the final check (Assessments#show).
  def after_create_path
    if @organisation.owner == current_user && @organisation.current_assessment.in_state?(:unpaid)
      return new_payment_path
    end

    root_path
  end

  def set_organisation!
    @organisation = current_user.organisation
  end

  def current_resource
    current_user
  end
end
