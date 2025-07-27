namespace :surveys do
  desc 'Duplicate a survey'
  task duplicate: :environment do
    survey_id = begin
      ENV.fetch('SURVEY_ID')
    rescue
      abort('Please specify an SURVEY_ID.')
    end

    Utilities::DuplicateSurvey.call(survey_id, dry_run: ENV['DRY_RUN'] != 'false')
  end

  desc 'Duplicate all active surveys for the new school year'
  task duplicate_for_new_year: :environment do
    target_year = ENV['TARGET_YEAR']&.to_i || (Date.current.year + 1)
    
    puts "Starting survey duplication for #{target_year}/#{target_year + 1}..."
    
    # Confirm with user
    print "\nDo you want to proceed with duplicating surveys for #{target_year}/#{target_year + 1}? (y/N): "
    confirmation = STDIN.gets.chomp.downcase
    
    unless confirmation == 'y' || confirmation == 'yes'
      puts "Operation cancelled."
      exit 0
    end
    
    begin
      new_surveys = Utilities::SurveyYearTransition.call(target_year)
      
      puts "\nNext steps:"
      puts "1. Review the duplicated surveys in the admin interface"
      puts "2. Make any necessary updates to questions or sections"
      puts "3. Publish the surveys when ready"
      puts "4. Set them as active surveys for the new year"
      
    rescue => e
      puts "Error: #{e.message}"
      exit 1
    end
  end

  private
end
