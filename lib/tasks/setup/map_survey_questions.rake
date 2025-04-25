namespace :setup do
  # example:
  # rails setup:map_survey_questions OLD_SURVEY_ID=44 NEW_SURVEY_ID=51 DRY_RUN=false
  desc 'Map questions from one survey to another by position and title similarity'
  task map_survey_questions: :environment do
    abort 'Pass OLD_SURVEY_ID' unless ENV['OLD_SURVEY_ID']
    abort 'Pass NEW_SURVEY_ID' unless ENV['NEW_SURVEY_ID']

    # Load the class from the script
    require Rails.root.join('script', 'map_survey_questions.rb')

    # Create the mapper
    old_survey_id = ENV['OLD_SURVEY_ID']
    new_survey_id = ENV['NEW_SURVEY_ID']
    dry_run = ENV['DRY_RUN'] != 'false'

    begin
      mapper = SurveyQuestionMapper.new(old_survey_id, new_survey_id, dry_run: dry_run)
      mapper.map_questions
      
      if dry_run
        puts "Run with DRY_RUN=false to apply these changes"
      end
    rescue => e
      abort "Error: #{e.message}\n#{e.backtrace.join("\n")}"
    end
  end
end 