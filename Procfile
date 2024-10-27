web: PSQL_STATEMENT_TIMEOUT=26s bin/rails s -p $PORT
webpack: bin/webpacker-dev-server
release: bin/rails db:migrate
redis: redis-server
sidekiq: bundle exec sidekiq --concurrency 5
