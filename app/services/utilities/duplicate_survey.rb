module Utilities
  class DuplicateSurvey
    def self.call(survey_id, dry_run: false)
      ActiveRecord::Base.transaction do
        # NOTE: this task will abort here with a clear error message if Survey is not found.
        original_survey = Survey.find(survey_id)

        new_survey = duplicate!(original_survey)

        # new_survey = original_survey.deep_clone include [sections: [question]]

        #---------------------------------------
        puts 'New survey ready for editing:'
        puts new_survey.attributes
        puts
        #---------------------------------------
        abort 'Not committing without DRY_RUN=false' unless dry_run == false

        return new_survey
      end
    end

    private

    def self.duplicate!(survey)
      new_survey = survey.copy!

      survey.sections.each do |original_section|
        new_section = original_section.copy_to(new_survey)
        new_section.save

        original_section.questions.each do |original_question|
          # don't copy child questions twice.
          next if original_question.parent_question_id.present?
          # copy questions, any child questions, and recommendations
          new_question = original_question.deep_clone include: [:child_questions, :new_questions]

          new_question.section = new_section
          new_question.why_important = original_question.why_important.dup

          new_question.save
        end
      end

      new_survey.save
      new_survey
    end
  end
end