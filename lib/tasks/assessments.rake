namespace :assessments do
  desc "Copy self assessment responses from one assessment to another"
  task :clone_self_assessment_responses, [:assessment_from_id, :assessment_to_id] => :environment do |task, args|
    assessment_from_id = args[:assessment_from_id]
    raise 'Specify assessment from ID' if assessment_from_id.blank?

    assessment_to_id = args[:assessment_to_id]
    raise 'Specify assessment to ID' if assessment_to_id.blank?

    Utilities::CopySelfAssessmentResponses.call(assessment_from_id, assessment_to_id)
  end
end
