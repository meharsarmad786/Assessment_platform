module Utilities
  class DuplicateSurvey
    def self.call(survey_id)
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
  end
end