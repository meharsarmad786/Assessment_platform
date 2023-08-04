namespace :surveys do
  desc 'Duplicate a survey'
  task duplicate: :environment do
    survey_id = begin
      ENV.fetch('SURVEY_ID')
    rescue
      abort('Please specify an SURVEY_ID.')
    end

    Utilities::DuplicateSurvey.call(survey_id)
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
