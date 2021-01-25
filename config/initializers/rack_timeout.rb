# Set the timeout to 28s, so that we're just under Heroku's timeout, which is
# 30s.
# See: https://github.com/sharpstone/rack-timeout
if defined?(Rack::Timeout)
  Rails.application.config.middleware.insert_before(
    Rack::Runtime,
    Rack::Timeout,
    {
      service_timeout: 28,
      wait_timeout: 28
    }
  )
  # Disable noisy logger.
  Rack::Timeout::Logger.disable
end
