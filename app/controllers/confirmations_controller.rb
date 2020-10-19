class ConfirmationsController < Devise::ConfirmationsController
  layout 'rainbow'

  private

  def after_confirmation_path_for(resource_name, resource)
    sign_in(resource)
    new_payment_path
  end
end
