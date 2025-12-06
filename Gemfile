source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '~> 3.1.4'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 6.1.7'
# Use postgresql as the database for Active Record
gem 'pg', '>= 0.18', '< 2.0'
# Use Puma as the app server
gem 'puma', '~> 7.1'
# Use SCSS for stylesheets
gem 'sass-rails', '>= 6'
# Transpile app-like JavaScript. Read more: https://github.com/rails/webpacker
gem 'shakapacker', '~> 6.0.0.rc.6'
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.11'
# Use Redis adapter to run Action Cable in production
gem 'redis', '~> 5.0'
# Use Active Model has_secure_password
# gem 'bcrypt', '~> 3.1.7'

# Use Active Storage variant
# gem 'image_processing', '~> 1.2'

# State machine for assessments
gem 'statesman', '~> 9.0.0'

# SideKiq
gem 'sidekiq', '~> 7.0.1'

gem 'haml-rails', '~> 2.0'
# Locking Haml to version 5 for rich_text support
gem 'haml', '< 6'

# For rendering markdown
gem 'redcarpet'

gem 'devise'
# For inviting reps to complete Self-Assessments
gem 'devise_invitable', '~> 2.0.0'
# 2FA for admins & reps
gem 'rotp'
gem 'rqrcode'

# For styling SVGs with CSS
gem 'inline_svg'

# GraphQL client, for DatoCMS
gem 'graphlient'

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '>= 1.4.2', require: false

# For protecting the staging environment
gem 'balrog'

# Sending emails
gem 'postmark-rails'

# Making magic (links)
gem 'jwt'

# Report errors
gem 'rollbar'

# rack-mini-profiler dependencies...
gem 'memory_profiler'
gem 'flamegraph'
gem 'stackprof'
# ...and the profiler
gem 'rack-mini-profiler'

# A lil' better than the default cookie store for a few reasons.
gem 'activerecord-session_store'

# Supress logs & exception reporting for Edgescan automated security scans
gem 'scan-suppressing-logger'

# Stripe for payments
gem 'stripe'

# For chatting to customers
gem 'intercom-rails'

# Test password strength.
gem 'devise_zxcvbn'

# For Pagination
gem 'kaminari'

# Hotwire
gem 'hotwire-rails'

# Mixpanel
gem 'mixpanel-ruby'

# For duplicating models with nested associations
gem 'deep_cloneable', '~> 3.2.0'

# handle HTTP requests
gem 'httparty'

group :development, :test do
  # For loading ENV variables
  gem 'dotenv-rails'
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'byebug', platforms: [:mri, :mingw, :x64_mingw]
  gem 'rspec-rails'
  # For reporting to Semaphore
  gem 'rspec_junit_formatter'
  # Parallel tests
  gem 'knapsack_pro', '~> 7.14.0'
  gem 'guard'
  gem 'guard-rspec'
  gem 'spring-commands-rspec'

  # Check code for syntax
  gem 'rubocop', require: false
  # Adopt the Shopify style guide <https://shopify.github.io/ruby-style-guide/>
  gem 'rubocop-shopify', require: false
  # Use overcommit to run rubocop as a git-hook
  gem 'overcommit', require: false

  gem 'pry-byebug'
  gem 'pry-rails'
end

group :development do
  # Access an interactive console on exception pages or by calling 'console' anywhere in the code.
  gem 'web-console', '>= 3.3.0'
  gem 'listen'
  # For rendering sent letter in the browser. Previously sent emails can be found here: http://localhost:3000/rails/mailers
  gem 'letter_opener'
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring'
  gem 'spring-watcher-listen', '~> 2.1.0'
  # For generating favicons from config generated at realfavicongenerator.net
  gem 'rails_real_favicon'
  # Better error pages in development
  gem 'better_errors'
  gem 'binding_of_caller'
end

group :test do
  # For feature tests
  gem 'capybara'
  gem 'selenium-webdriver'
  # Automatically open HTML saved with `save_and_open_page`
  gem 'launchy', '~> 2.5'
  # Code coverage reporting to codecov.io
  gem 'codecov', require: false
  gem 'factory_bot_rails'
  gem 'ffaker'
  # For nicer email matchers than accessing ActionMailer by hand
  gem 'email_spec', '~> 2.2'
  # For visual testing
  gem 'percy-capybara'
  # For communicating with our memcache server to cache DatoCMS calls
  gem 'dalli'
  # For managing session cookies in tests
  gem 'show_me_the_cookies'
  # For testing common rails functionality
  gem 'shoulda-matchers', '~> 5.3'
  # Get screenshots of failures
  gem 'capybara-screenshot'
  # For stubbing and setting expectations on HTTP requests
  gem 'webmock'
end

group :production do
  # APM and DB monitoring
  gem 'scout_apm'

  # Timeout slow requests. Require rack/timeout/base so we can insert it
  # ourselves in config/initializers/rack_timeout.rb
  gem 'rack-timeout', require: 'rack/timeout/base'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]
