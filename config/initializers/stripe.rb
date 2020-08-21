Stripe.api_key = Rails.application.credentials.stripe[:secret_key][Rails.application.config.stripe_environment]
