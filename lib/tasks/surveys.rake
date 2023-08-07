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

  private
end
