class ConfirmationsController < Devise::ConfirmationsController
  layout 'rainbow'

  private

  def after_confirmation_path_for(resource_name, resource)
    sign_in(resource)
    # This is a workaround to avoid the payment process on review apps.
    # TODO: Remove this and create webhooks automatically on boot.
    if ENV["HEROKU_PR_NUMBER"].present?
      current_user.owner_of.current_assessment.update!(paid_at: Time.now)
      return new_otp_secret_path
    end
    new_payment_path
  end
end
