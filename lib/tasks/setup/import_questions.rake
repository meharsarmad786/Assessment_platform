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
      %w(db/seeds/school-employee-questions.csv
         db/seeds/school-representative-questions.csv
         db/seeds/business-employee-questions.csv
         db/seeds/business-representative-questions.csv).each do |file|

        puts "\nImporting #{file}..."
        
        QuestionImporter.new(file).import!
      end
    end
  end
end
