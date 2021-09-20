require 'csv'

namespace :setup do
  desc 'Load all the questions into the DB. Specify the file with ENV[FILE_PATH].'
  task import_questions: :environment do
    if ENV['HEROKU_API_KEY'] && !ENV['FORCE']
      puts <<~WARN.squish
        Skipping setup:import_questions because it looks like we are a review
        app, and FORCE is not set.
      WARN
      next
    end

    if ENV['CLEAN']
      warn 'Removing existing sections if you press enter...'
      STDIN.gets
      Section.destroy_all
    end

    if ENV['FILE_PATH'].present?
      file = Rails.root.join ENV['FILE_PATH']

      unless File.exist?(file)
        throw "#{file_path} not found. Supply an alternative FILE_PATH"
      end

      QuestionImporter.new(file).import!
    else
      base_path = if ENV['USE_LIVE_QUESTIONS']
        'db/seeds/live'
      else
        'db/seeds'
      end

      %w(school-employee-questions.csv
         school-representative-questions.csv
         business-employee-questions.csv
         business-representative-questions.csv).each do |f|
        path = Rails.root.join base_path, f

        puts "\nImporting #{path}..."

        QuestionImporter.new(path).import!
      end
    end
  end
end
