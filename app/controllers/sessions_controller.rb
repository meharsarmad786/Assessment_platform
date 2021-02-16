class SessionsController < Devise::SessionsController
  include ::Otp::AuthenticationRoutes

  skip_before_action :authenticate_with_otp!
  before_action :authenticate_user!, only: [:one_time_password, :sign_in_with_one_time_password]

  layout 'rainbow'

  def current_resource
    current_user
  end
end
