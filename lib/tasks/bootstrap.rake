desc 'Bootstrap an app, suitable for setting up Heroku review apps'
task bootstrap: ['setup:import_staging', 'db:migrate', :environment, 'setup:import_questions'] do
  puts 'Done!'
end
