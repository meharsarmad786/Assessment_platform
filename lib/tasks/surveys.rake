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
      duplicate!(original_survey)

      abort 'Not committing without DRY_RUN=false' unless ENV['DRY_RUN'] == 'false'
    end
  end

  def copy_survey(original_survey)
    new_survey = original_survey.dup
    new_survey.draft = true
    new_survey.save
    new_survey
  end

  def copy_section(new_survey, original_section)
    new_section = original_section.dup
    new_section.survey = new_survey
    new_section.save
    new_section
  end

  def copy_question(new_section, original_question)
    new_question = original_question.dup
    new_question.section = new_section
    new_question.child_questions = original_question.child_questions.map(&:dup)
    new_question.save
    new_question
  end

  def copy_recommendation(new_question, original_recommendation)
    new_recommendation = original_recommendation.dup
    new_recommendation.body = original_recommendation.body
    new_recommendation.question = new_question
    new_recommendation.save
    new_recommendation
  end

  def duplicate!(original_survey)
    new_survey = copy_survey(original_survey)

    original_survey.sections.each do |original_section|
      new_section = copy_section(new_survey, original_section)

      original_section.questions.each do |original_question|
        new_question = copy_question(new_section, original_question)

        original_question.recommendations.each do |original_recommendation|
          copy_recommendation(new_question, original_recommendation)
        end
      end
    end
    new_survey
  end
end
