require 'csv'

namespace :one_off do
  desc "Load all the questions into the DB. Specify the file with ENV[FILE_PATH]."
  task :import_questions => :environment do
    # Load in the CSV
    #
    # Interate over each row
    # Create a new section if needed.
    # Create new questions for that section
    #
    file_path = ENV['FILE_PATH'] || 'survey_questions.csv'
    file = Rails.root.join(file_path)

    unless File.exists?(file)
      throw 'Supply a FILE_PATH or add a .csv file called survey_questions.csv to repo'
    end

    ActiveRecord::Base.transaction do
      current_section = nil
      CSV.foreach(file, headers: true) do |row|
        # Skip the row if the section number is blank
        next unless row["section_number"]

        if !current_section || row['section_number'] != current_section.number
          current_section = Section.find_or_create_by!(
            number: row['section_number'],
            title: row['section_title'],
            duration: row['duration'],
            survey: row['survey']
          )
        end
        question_attributes = row.to_hash.slice('number', 'title', 'response_type', 'help')
        current_section.questions.create! question_attributes
      end
      puts 'Survey questions imported'
    end
  end
end
