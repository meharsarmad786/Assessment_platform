namespace :maintenance do
  desc 'Recalculate assessment marks'
  task recalculate_assessment_marks: :environment do
    Assessment.transaction do
      Assessment.completed.find_each do |assessment|
        current_mark = assessment.mark
        AssessmentMarker.new(assessment.id).mark!
        assessment.reload
        if assessment.mark != current_mark
          puts "Assessment #{assessment.id} (year #{assessment.created_at.year}) for #{assessment.organisation.name} changed from #{current_mark} to #{assessment.mark}"
        end
      end

      raise ActiveRecord::Rollback unless ENV['DRY_RUN'] == 'false'
    end
  end
end
