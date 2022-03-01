class SessionsController < Devise::SessionsController
  include ::Otp::AuthenticationRoutes

  layout 'rainbow'
end
