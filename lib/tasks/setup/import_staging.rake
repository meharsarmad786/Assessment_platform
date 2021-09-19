require 'English'

namespace :setup do
  # Only applicable in a review app environment. If a HEROKU_API_KEY is
  # present, use it to pull the staging database to this review app.
  #
  # Requires the Heroku CLI buildback:
  # <https://github.com/heroku/heroku-buildpack-cli>
  task :import_staging do
    unless ENV['HEROKU_API_KEY']
      puts 'Skipping setup:import_staging, no HEROKU_API_KEY present'
      return
    end

    %x(command -v heroku)
    unless $CHILD_STATUS.success?
      puts 'Skipping setup:import_staging, could not find Heroku CLI'
      return
    end

    # Heroku runs our release command (which we use to migrate the DB) before
    # running the postdeploy script (which includes this rake task). So we need
    # to start again to pull the latest staging DB in (heroku pg:pull doesn't
    # work unless the database is empty)
    %x(heroku pg:reset DATABASE)

    # Pull from DATABASE_URL on staging to $DATABASE_URL (which will expand
    # to this app's database)
    %x(heroku pg:pull DATABASE_URL $DATABASE_URL --app gec-assessment-staging)
  end
end
