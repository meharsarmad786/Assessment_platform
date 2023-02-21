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
      #---------------------------------------
      puts 'New survey ready for editing:'
      puts new_survey.attributes
      puts
      #---------------------------------------
      abort 'Not committing without DRY_RUN=false' unless ENV['DRY_RUN'] == 'false'
    end
  end

  private

  def duplicate!(survey)
    new_survey = survey.copy!

    survey.sections.each do |original_section|
      new_section = original_section.copy_to(new_survey)
      new_section.save

      original_section.questions.each do |original_question|
        # don't copy child questions twice.
        next if original_question.parent_question_id.present?
        # copy questions, any child questions, and recommendations
        original_question.deep_copy_to!(new_section)
      end
    end

    new_survey.save
    new_survey
  end
end
