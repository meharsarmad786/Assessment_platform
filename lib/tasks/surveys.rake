namespace :surveys do
  desc 'Duplicate a survey'
  task duplicate: :environment do
    survey_id = begin
      ENV.fetch('SURVEY_ID')
    rescue
      abort('Please specify an SURVEY_ID.')
    end

    ActiveRecord::Base.transaction do
      # NOTE: this task will abort here with a clear error message if Survey is not found.
      original_survey = Survey.find(survey_id)
      new_survey = duplicate!(original_survey)

      abort 'Not committing without DRY_RUN=false' unless ENV['DRY_RUN'] == 'false'
    end
  end

  def copy_survey(original_survey)
    new_survey = original_survey.dup
    new_survey.draft = true
    new_survey.save
    new_survey
  end

  def duplicate!(original_survey)
    new_survey = original_survey.copy!

    original_survey.sections.each do |original_section|
      new_section = original_section.copy_to(new_survey)
      new_section.save

      original_section.questions.each do |original_question|
        # copy questions and any child questions, and recommendations
        original_question.deep_copy_to!(new_section)
      end
    end

    new_survey.save
    new_survey
  end
end
