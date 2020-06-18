Balrog::Middleware.setup do |config|
  config.set_password_hash '$2a$12$4MOpRFYa/XnF9QgyuY8KCOeH0fCtKZTgRrc5pmpBmRd9b.jKtCIYW'
  config.set_session_expiry 30.minutes
end
