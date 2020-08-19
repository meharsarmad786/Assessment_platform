class QuestionImporter

  def initialize(file_path)
    @file_path = Rails.root.join(file_path)

    unless File.exists? @file_path
      throw "#{@file_path} not found."
    end
  end

  def import!
    ActiveRecord::Base.transaction do
      current_section = nil
      CSV.foreach(@file_path, headers: true) do |row|
        # Skip the row if the section number is blank
        next unless row["section_number"]

        if !current_section || row['section_number'] != current_section.number
          current_section = Section.find_or_create_by!(
            organisation_type: Section.organisation_types[row['organisation_type']],
            number: row['section_number'],
            title: row['section_title'],
            duration: row['duration'],
            survey: row['survey']
          )
        end

        # All the easy stuff 
        question = current_section.questions.new(row.to_hash.slice(
          'number', 'title', 'response_type', 'help', 'resource_one', 'resource_two', 'resource_three' 
        ))

        %w(reverse_score do_now do_next).each do |col|
          question[col] = row[col].present?
        end

        if question.tick?
          question.options = row['options'].split("\n").compact.map(&:strip)
        end
        question.save!
      end
      puts 'Survey questions imported'
    end
  end

end
