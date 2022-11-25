Balrog::Middleware.setup do |config|
  config.set_password_hash '$2a$12$o5x.ofrLMtutbTQZa7n.hORxMug3eWx9PkOHz11sZx6zS4FC9rn8S'
  config.set_session_expiry 30.minutes
end
