desc 'Bootstrap an app, suitable for setting up Heroku review apps'
task bootstrap: ['setup:import_staging_backup', 'db:migrate', :environment, 'setup:import_questions'] do
  puts 'Done!'
end
