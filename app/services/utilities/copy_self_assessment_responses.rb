module Utilities
  class CopySelfAssessmentResponses
    def self.call(assessment_from_id, assessment_to_id)
      ActiveRecord::Base.transaction do
        assessment_from = Assessment.find(assessment_from_id)
        assessment_to = Assessment.find(assessment_to_id)

        raise 'Must be launched' unless assessment_to.in_state?(:self_assessment_launched)
        raise 'Must belong to the same organisation' if assessment_from.organisation != assessment_to.organisation

        assessment_from.submissions.where(result_type: 'SelfAssessment').each do |submission|
          new_submission = submission.dup
          new_submission.assessment = assessment_to
          new_submission.result = submission.result.dup

          submission.answers.each do |answer|
            new_answer = answer.dup
            new_answer.submission = new_submission

            new_answer_value = new_answer.answer_value.dup
            new_answer.answer_value = new_answer_value

            new_answer.save
          end

          new_submission.save
        end

        assessment_to.transition_to! :self_assessment_closed
      end
    end
  end
end
