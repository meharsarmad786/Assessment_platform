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
      question_section_map = {}

      CSV.foreach(@file_path, headers: true) do |row|
        # Skip the row if the section number is blank
        next unless row["section_number"]

        if !current_section || row['section_number'] != current_section.number
          # Quite important that the sections are all in order in the CSVs...
          current_section_questions = []
          current_section = Section.find_or_create_by!(
            organisation_type: Section.organisation_types[row['organisation_type']],
            number: row['section_number'],
            title: row['section_title'],
            duration: row['duration'],
            survey: row['survey']
          )

          question_section_map[current_section] ||= []
        end

        # Find an existing question with this number
        question = current_section.questions.find_or_initialize_by(
          number: row['number']
        )
        # Update stuff about it
        question.attributes = row.to_hash.slice(
          'title', 'response_type', 'help', 'resource_one', 'resource_two', 'resource_three'
        )

        %w(reverse_score do_now do_next).each do |col|
          question[col] = row[col].present?
        end

        if question.tick?
          question.options = row['options'].split("\n").compact.map(&:strip)
        end
        question.save!

        question_section_map[current_section] << question
      end
      puts 'Survey questions imported'
      
      puts 'Making sure sections have the right questions...'
      question_section_map.each do |s, questions|
        s.questions = questions
      end
    end
  end

end
