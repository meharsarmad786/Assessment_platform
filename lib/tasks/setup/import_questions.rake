require 'csv'

namespace :setup do
  desc "Load all the questions into the DB. Specify the file with ENV[FILE_PATH]."
  task :import_questions => :environment do
    if ENV["CLEAN"]
      warn "Removing existing sections if you press enter..."
      STDIN.gets
      Section.destroy_all
    end

    if ENV['FILE_PATH'].present?
      file = Rails.root.join ENV['FILE_PATH']

      unless File.exists?(file)
        throw "#{file_path} not found. Supply an alternative FILE_PATH"
      end

      QuestionImporter.new(file).import!
    else
      if ENV["USE_LIVE_QUESTIONS"]
        base_path = "db/seeds/live"
      else
        base_path = "db/seeds"
      end

      %w(school-employee-questions.csv
         school-representative-questions.csv
         business-employee-questions.csv
         business-representative-questions.csv).each do |file|

        path = Rails.root.join base_path, file

        puts "\nImporting #{path}..."
        
        QuestionImporter.new(path).import!
      end
    end
  end
end
