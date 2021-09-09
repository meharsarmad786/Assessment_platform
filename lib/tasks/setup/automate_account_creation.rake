namespace :setup do
  desc "Automatically complete a representative survey"
  task complete_representative_survey: :environment do
    abort "Pass EMAIL" unless ENV["EMAIL"]

    ActiveRecord::Base.transaction do
      # Completing a representative survey means:
      # 1. Creating a new Submission & SelfAssessment for that rep, location,
      #    and assessment.
      # 2. Answering every question in the representative survey for that
      #    assessment.
      # 3. Marking the submission as submitted.

      representative = User.find_by! email: ENV["EMAIL"]
      # Check they're actually a rep
      if representative.representative_for.none?
        abort "That user is not a rep for any locations"
      end

      # For now we don't need the ability to complete multiple assessments for
      # one rep, so also abort if they have more than one location
      if representative.representative_for.count > 1
        abort "Completing more than one self-assessment for a rep is unsupported"
      end

      # Make sure there isn't already a submission
      if representative.self_assessments.any?
        abort "Representative already has a self assessment. This is unsupported right now."
      end

      location = representative.representative_for.first
      assessment = location.assessment

      # Create the self-assessment and the submission
      self_assessment = representative.self_assessments.create!
      submission = Submission.create! result: self_assessment, assessment: assessment, location: location

      # For each section, answer all the questions with a random answer
      assessment.representative_survey.sections.each do |section|
        section.questions.each do |question|
          answer = submission.answers.new(question: question)

          case question.response_type
          when "progress"
            # Pick a random progress answer (0-3)
            chosen_option = rand(4)
            answer.answer_value = ProgressValue.create!(chosen_option: chosen_option)
          when "tick"
            # Pick some random options
            chosen_options = question.options.each_with_object({}) do |option, acc|
              acc[option] = rand(2)
            end
            answer.answer_value = TickValue.create!(options: chosen_options)
          end

          answer.save!
        end
      end

      # Safety check
      unless submission.is_completed?
        abort "Submission did not complete successfully. Giving up"
      end

      submission.update!(submitted_at: Time.now)
      puts "Self assessment submitted successfully"

      if assessment.self_assessment_complete?
        puts "This was the last self assessment; closing self assessments for this assessment"
        assessment.transition_to! :self_assessment_closed
      end

      abort "Not committing without DRY_RUN=false" unless ENV["DRY_RUN"] == "false"
    end
  end
end
