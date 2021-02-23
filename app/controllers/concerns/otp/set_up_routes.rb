# Module to contain common routes between Admin::OtpSecretsController
# and OtpSecretsController.
module Otp::SetUpRoutes
  extend ActiveSupport::Concern

  def new
    @otp_secret = ROTP::Base32.random
    totp = ROTP::TOTP.new(
      @otp_secret, issuer: 'The GEC'
    )
    @qr_code = RQRCode::QRCode
      .new(totp.provisioning_uri(current_resource.email))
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
      current_resource.update(
        otp_secret: @otp_secret, last_otp_at: Time.now.to_i
      )
      redirect_to(
        after_create_path,
        notice: 'Successfully configured two-factor authentication for your account'
      )
    else

      flash.now[:alert] = 'The code you provided was invalid, please try again.'
      @qr_code = RQRCode::QRCode
        .new(totp.provisioning_uri(current_resource.email))
        .as_svg(module_size: 3)
      render :new
    end
  end
end
