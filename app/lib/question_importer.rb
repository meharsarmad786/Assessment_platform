class QuestionImporter

  def initialize(file_path)
    @file_path = Rails.root.join(file_path)

    unless File.exists? @file_path
      throw "#{@file_path} not found."
    end

    # Parse the file; we had trouble with dodgy line endings.
    csv = File.read(@file_path)
    # Fix the line endings
    @csv = csv.encode universal_newline: true
  end

  # this is broken, not converted to survey model yet
  def import!
    ActiveRecord::Base.transaction do
      current_section = nil
      question_section_map = {}

      business_representative = Survey.find_or_initialize_by(
        name: '2020 Business SA',
        live: true,
        respondent_type: Survey.respondent_types['representative'],
        organisation_type: Survey.organisation_types['business']
      )
      business_representative.save
      business_employee = Survey.find_or_initialize_by(
        name: '2020 Business EA',
        live: true,
        respondent_type: Survey.respondent_types['employee'],
        organisation_type: Survey.organisation_types['business']
      )
      business_employee.save
      school_representative = Survey.find_or_initialize_by(
        name: '2020 Education SA',
        live: true,
        respondent_type: Survey.respondent_types['representative'],
        organisation_type: Survey.organisation_types['school']
      )
      school_representative.save
      school_employee = Survey.find_or_initialize_by(
        name: '2020 Education EA',
        live: true,
        respondent_type: Survey.respondent_types['employee'],
        organisation_type: Survey.organisation_types['school']
      )
      school_employee.save

      CSV.parse(@csv, headers: true).each do |row|
        # Skip the row if the section number is blank
        next unless row["section_number"]

        if !current_section || row['section_number'] != current_section.number
          # Quite important that the sections are all in order in the CSVs...
          survey = Survey.find_by(respondent_type: row['survey'], organisation_type: Survey.organisation_types[row['organisation_type']])
          current_section = Section.find_or_initialize_by(
            survey_id: survey.id,
            org_type_enum: Section.org_type_enums[row['organisation_type']], # todo remove
            number: row['section_number'],
            survey_enum: row['survey'] # todo remove
          ).tap do |section|
            section.title = row['section_title']
            section.lead = row['section_lead']
            section.duration = row['duration']
            section.save!
          end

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
