# Manages setting up 2FA for admins.
class OtpSecretsController < ApplicationController
  skip_before_action :authenticate_with_otp!

  def new
    @organisation_type = organisation.organisation_type

    @otp_secret = ROTP::Base32.random
    totp = ROTP::TOTP.new(
      @otp_secret, issuer: 'The GEC'
    )
    @qr_code = RQRCode::QRCode
      .new(totp.provisioning_uri(current_user.email))
      .as_svg(module_size: 3)
  end

  def create
    @otp_secret = params[:otp_secret]
    totp = ROTP::TOTP.new(
      @otp_secret, issuer: 'The GEC'
    )

    last_otp_at = totp.verify(
      params[:otp_attempt], drift_behind: 15
    )

    if last_otp_at
      # NOTE: last_otp_at is only precise to 30 seconds. We need greater
      # precision because we compare last_otp_at to current_sign_in_at elsewhere.
      # This is why I've used `Time.now.to_i`.
      current_user.update(
        otp_secret: @otp_secret, last_otp_at: Time.now.to_i
      )
      redirect_to(
        after_create_path,
        notice: 'Successfully configured two-factor authentication for your account'
      )
    else
      # We need this to render :new
      @organisation_type = organisation.organisation_type

      flash.now[:alert] = 'The code you provided was invalid, please try again.'
      @qr_code = RQRCode::QRCode
        .new(totp.provisioning_uri(current_user.email))
        .as_svg(module_size: 3)
      render :new
    end
  end


  private

  # Decide where to go once 2FA is enabled. If the assessment is a business,
  # go to the custom filters part of the signup journey (Assessments#edit), or if
  # it's a school go straight to the final check (Assessments#show).
  def after_create_path
    return root_path if current_user.viewable_organisation

    assessment = organisation.current_assessment
    return edit_assessment_path(assessment) if organisation.business?

    assessment_path(assessment)
  end

  def organisation
    @organisation ||= current_user.owner_of || current_user.viewable_organisation
  end
end
