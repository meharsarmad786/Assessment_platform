# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require File.expand_path('../config/environment', __dir__)
# Prevent database truncation if the environment is production
abort('The Rails environment is running in production mode!') if Rails.env.production?
require 'rspec/rails'
# Add additional requires below this line. Rails is not loaded until this point!
require 'percy/capybara'

# Setup sidekiq testing
require 'sidekiq/testing'
Sidekiq::Testing.fake!

require 'capybara-screenshot/rspec'

# To allow CSS and Javascript to be loaded when we use save_and_open_page, the
# development server must be running at localhost:5000 as specified below.
Capybara.asset_host = 'http://localhost:5000'

Capybara.javascript_driver = :selenium_chrome_headless

# Click on labels if the input is hidden; easy way of dealing with our swanky
# checkboxes and radio button.
Capybara.automatic_label_click = true

# If you need to visually inspect what's happening:
if ENV['LOAD_CHROME_BROWSER']
  Capybara.javascript_driver = :selenium_chrome
end

# the port number will always be the same in percy
Capybara.server_port = 3001

Capybara.default_max_wait_time = 10

class JavaScriptError < StandardError; end

Dir[Rails.root.join('spec', 'support', '**', '*.rb')].sort.each { |f| require f }

# Checks for pending migrations and applies them before tests are run.
# If you are not using ActiveRecord, you can remove these lines.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  puts e.to_s.strip
  exit 1
end
RSpec.configure do |config|
  # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
  config.fixture_path = "#{Rails.root}/spec/fixtures"

  # If you're not using ActiveRecord, or you'd prefer not to run each of your
  # examples within a transaction, remove the following line or assign false
  # instead of true.
  config.use_transactional_fixtures = true

  # You can uncomment this line to turn off ActiveRecord support entirely.
  # config.use_active_record = false

  # RSpec Rails can automatically mix in different behaviours to your tests
  # based on their file location, for example enabling you to call `get` and
  # `post` in specs under `spec/controllers`.
  #
  # You can disable this behaviour by removing the line below, and instead
  # explicitly tag your specs with their type, e.g.:
  #
  #     RSpec.describe UsersController, type: :controller do
  #       # ...
  #     end
  #
  # The different available types are documented in the features, such as in
  # https://relishapp.com/rspec/rspec-rails/docs
  config.infer_spec_type_from_file_location!

  # Filter lines from Rails gems in backtraces.
  config.filter_rails_from_backtrace!
  # arbitrary gems may also be filtered via:
  # config.filter_gems_from_backtrace("gem name")

  #  Help us, Devise!
  config.include Devise::Test::IntegrationHelpers, type: :feature
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Devise::Test::ControllerHelpers, type: :controller
  config.include ActiveJob::TestHelper
  config.include WindowHelpers, type: :feature

  # So we can just do create() and build()
  config.include FactoryBot::Syntax::Methods

  # Include these TimeHelpers
  config.include ActiveSupport::Testing::TimeHelpers

  config.before(:each, :visual) do
    # Visual tests should use an identical FFaker seed so that they are always
    # visually identical.
    FFaker::Random.seed = 1337

    # They also need a reset FactoryBot so the sequences (e.g. numbers)
    # are always the same
    FactoryBot.reload
  end

  # We use this to simulate closing and opening the browser
  config.include ShowMeTheCookies, type: :feature
end

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
