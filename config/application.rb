require_relative 'boot'

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
require "sprockets/railtie"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module AssessmentPlatform
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 6.1
    #
    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # Don't generate system test files.
    config.generators.system_tests = nil
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
    #
    # By default, use uat keys for Stripe.
    config.stripe_environment = :uat
    #
    # By default, use an environment variable for our Stripe tax rate ID,
    # that allows us to configure it easily in different Heroku environments
    config.stripe_tax_rate_id = ENV["STRIPE_TAX_RATE_ID"]
    #
    # Rails UJS includes helpers for sending links and forms over
    # XMLHttpRequest, so you can respond with Ajax. Turbo supersedes this
    # functionality, so we have to configure it here manually.
    # https://github.com/hotwired/turbo-rails#compatibility-with-rails-ujs
    config.action_view.form_with_generates_remote_forms = false

    # Disable field_with_errors because we have a lot of custom styles
    # that don't appreciate a <div> being added to the DOM.
    ActionView::Base.field_error_proc = Proc.new do |html_tag, instance|
      html_tag
    end
  end
end
