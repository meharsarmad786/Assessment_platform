class PasswordsController < Devise::PasswordsController
  layout 'rainbow'

  def update
    super do |_resource|
      reset_2fa
    end
  end

  private

  def reset_2fa
    resource.update(last_otp_at: nil) if password_reset_successful?
  end

  def password_reset_successful?
    resource.errors.empty?
  end
end
