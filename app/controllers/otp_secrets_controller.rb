# Manages setting up 2FA.
class OtpSecretsController < ApplicationController
  include ::Otp::SetUpRoutes
  skip_before_action :authenticate_with_otp!
  before_action :authenticate_user!
  before_action :two_factor_auth_enabled?

  def new
    @organisation = organisation
    @organisation_type = organisation.organisation_type
    # Call the #new method in the Otp::SetUpRoutes module
    super
  end

  def create
    # We need this to render :new, if there is an error
    @organisation = organisation
    @organisation_type = organisation.organisation_type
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
    return root_path if current_user.viewable_organisation

    assessment = organisation.current_assessment

    return edit_assessment_path(assessment) if organisation.business?

    if organisation.school_type ==  "multi_academy_trust"
      organisation.update!(has_locations: true, has_departments: false)
      return new_location_path
    end

    assessment_path(assessment)
  end

  def organisation
    current_user.owner_of || current_user.viewable_organisation
  end

  def current_resource
    current_user
  end
end
