require 'csv'

namespace :one_off do
  desc 'Load all the questions into the DB.'
  task :import_questions => :environment do
    # Load in the CSV
    #
    # Interate over each row
    # Create a new section if needed.
    # Create new questions for that section
    #
    file = Rails.root.join('survey_questions.csv')

    unless file
      throw 'Add a .csv file called survey_questions.csv to repo'
    end

    ActiveRecord::Base.transaction(requires_new: true) do
      begin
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
          question_attributes = row.to_hash.except(
            'section_number', 'section_title', 'duration', 'survey'
          )
          current_section.questions.create! question_attributes
        end
        p Section.all
        puts 'Self-assessment survey updated'
      rescue => e
        puts e
        raise ActiveRecord::Rollback
      end
    end
  end
end