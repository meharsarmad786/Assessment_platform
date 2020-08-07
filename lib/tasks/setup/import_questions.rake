require 'csv'

namespace :setup do
  desc "Load all the questions into the DB. Specify the file with ENV[FILE_PATH]."
  task :import_questions => :environment do
    if ENV["CLEAN"]
      warn "Removing existing sections if you press enter..."
      STDIN.gets
      Section.destroy_all
    end

    # Load in the CSV
    #
    # Interate over each row
    # Create a new section if needed.
    # Create new questions for that section
    #
    file_path = ENV['FILE_PATH'] || 'db/seeds/questions.csv'
    file = Rails.root.join(file_path)

    unless File.exists?(file)
      throw "#{file_path} not found. Supply an alternative FILE_PATH"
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
        # All the easy stuff 
        question = current_section.questions.new(row.to_hash.slice(
          'number', 'title', 'response_type', 'help'
        ))

        # If there is a 'x' in the cell for `reverse_score` set the attribute
        # to true on the question.
        question[:reverse_score] = row['reverse_score'].present?

        if question.tick?
          question.options = row['options'].split("\n").compact.map(&:strip)
        end
        question.save!
      end
      puts 'Survey questions imported'
    end
  end
end
