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
      next
    end

    cli_present = system "/bin/sh -c 'command -v heroku'"
    unless cli_present
      puts 'Skipping setup:import_staging, could not find Heroku CLI'
      next
    end

    # Heroku runs our release command (which we use to migrate the DB) before
    # running the postdeploy script (which includes this rake task). So we need
    # to start again to pull the latest staging DB in (heroku pg:pull doesn't
    # work unless the database is empty)
    reset_successful = system 'heroku pg:reset DATABASE --app $HEROKU_APP_NAME --confirm $HEROKU_APP_NAME'
    unless reset_successful
      warn 'Failed to reset DATABASE'
      next
    end

    # Pull from DATABASE_URL on staging to $DATABASE_URL (which will expand
    # to this app's database)
    system 'heroku pg:pull DATABASE_URL $DATABASE_URL --app gec-assessment-staging'
  end
end
