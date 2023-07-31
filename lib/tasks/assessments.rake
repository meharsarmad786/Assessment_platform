namespace :assessments do
  desc "Copy self assessment responses from one assessment to another"
  task clone_self_assessment_responses: :environment do
    old_assessment_id = begin
      ENV.fetch('OLD_ASSESSMENT_ID')
    rescue
      abort('Specify old assessment ID')
    end

    new_assessment_id = begin
      ENV.fetch('NEW_ASSESSMENT_ID')
    rescue
      abort('Specify new assessment ID')
    end

    ActiveRecord::Base.transaction do
      original_assessment = Assessment.find(old_assessment_id)
      new_assessment = Assessment.find(new_assessment_id)

      abort 'Must be launched' unless new_assessment.in_state?(:self_assessment_launched)
      abort 'Must belong to the same organisation' if original_assessment.organisation != new_assessment.organisation

      original_assessment.submissions.where(result_type: 'SelfAssessment').each do |submission|
        new_submission = submission.dup
        new_submission.assessment = new_assessment
        new_submission.save
      end

      new_assessment.transition_to! :self_assessment_closed
    end
  end
end
