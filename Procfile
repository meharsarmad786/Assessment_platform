web: bin/rails s -p $PORT
release: bin/rails db:migrate
redis: redis-server
sidekiq: bundle exec sidekiq --concurrency 5