module Utilities
  class DuplicateSurvey
    def self.call(survey_id, dry_run: false)
      ActiveRecord::Base.transaction do
        # NOTE: this task will abort here with a clear error message if Survey is not found.
        original_survey = Survey.find(survey_id)

        new_survey = original_survey.deep_clone include: [sections: [questions: [:child_questions, :new_questions, :rich_text_why_important]]]
        new_survey.save

        #---------------------------------------
        puts 'New survey ready for editing:'
        puts new_survey.attributes
        puts
        #---------------------------------------
        abort 'Not committing without DRY_RUN=false' unless dry_run == false

        return new_survey
      end
    end
  end
end
