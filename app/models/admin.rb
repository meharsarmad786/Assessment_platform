class Admin < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :trackable, :rememberable, :validatable

  # last_otp_at only accurate to 30 seconds.
  def last_otp_was_at_sign_in?
    last_otp_at >= current_sign_in_at.to_i - 30
  end

  def should_sign_in_with_2fa?
    last_otp_at && !last_otp_was_at_sign_in?
  end

  # All admins require OTP.
  def otp_enabled?
    true
  end

  # I don't think we track admin actions in mixpanel but just in case..
  def mixpanel_user_role
    'Admin'
  end

  def mixpanel_user_id
    "admin-#{id}"
  end
end
