namespace :setup do
  # example:
  # rails setup:complete_representative_survey EMAIL='representative_email' DRY_RUN=false
  desc 'Automatically complete a representative survey.'
  task complete_representative_survey: :environment do
    abort 'Pass EMAIL' unless ENV['EMAIL']

    ActiveRecord::Base.transaction do
      # Completing a representative survey means:
      # 1. Creating a new Submission & SelfAssessment for that rep, location,
      #    and assessment.
      # 2. Answering every question in the representative survey for that
      #    assessment.
      # 3. Marking the submission as submitted.

      representative = User.find_by! email: ENV['EMAIL']
      # Check they're actually a rep
      if representative.representative_for.none?
        abort 'That user is not a rep for any locations'
      end

      # Find the self-assessments a representative is due to do
      self_assessment_locations = representative.incomplete_self_assessments

      # For now we don't need the ability to complete multiple assessments for
      # one rep, so also abort if they have more than one location
      if self_assessment_locations.count > 1
        abort 'Completing more than one self-assessment for a rep is unsupported'
      end

      location = self_assessment_locations.first
      assessment = location.assessment

      # Create the self-assessment and the submission
      self_assessment = representative.self_assessments.create!
      submission = Submission.create! result: self_assessment, assessment: assessment, location: location

      # For each section, answer all the questions with a random answer
      assessment.representative_survey.sections.each do |section|
        section.questions.each do |question|
          answer = submission.answers.new(question: question)

          case question.response_type
          when 'progress'
            # Pick a random progress answer (0-3)
            chosen_option = rand(4)
            answer.answer_value = ProgressValue.create!(chosen_option: chosen_option)
          when 'tick'
            # Pick some random options
            chosen_options = question.options.each_with_object({}) do |option, acc|
              acc[option] = rand(2)
            end
            answer.answer_value = AnswerValueCreators::AnswerValueCreator.new(question, { 'options' => chosen_options }, answer).call
            answer
          end

          answer.save!
        end
      end

      # Safety check
      unless submission.is_completed?
        abort 'Submission did not complete successfully. Giving up'
      end

      submission.update!(submitted_at: Time.now)
      puts 'Self assessment submitted successfully'

      if assessment.self_assessment_complete?
        puts 'This was the last self assessment; closing self assessments for this assessment'
        assessment.transition_to! :self_assessment_closed
      end

      abort 'Not committing without DRY_RUN=false' unless ENV['DRY_RUN'] == 'false'
    end
  end

  # example:
  #
  # with groups:
  # rails setup:complete_employee_surveys COUNT=20 OWNER_EMAIL=owner@example.com LOCATION=London GROUP=Management EMAIL_PREFIX=london-management DRY_RUN=false
  #
  # without groups:
  # rails setup:complete_employee_surveys COUNT=20 OWNER_EMAIL=owner@example.com LOCATION=London EMAIL_PREFIX=london DRY_RUN=false
  desc 'Automatically complete a bunch of staff surveys'
  task complete_employee_surveys: :environment do
    Development::SurveyResponsesGenerator.new(
      count: ENV['COUNT'],
      owner_email: ENV['OWNER_EMAIL'],
      location: ENV['LOCATION'],
      group: ENV['GROUP'],
      survey_response_type: 'staff',
      email_prefix: ENV['EMAIL_PREFIX'],
      dry_run: ENV['DRY_RUN'] != 'false'
    ).call
  rescue => e
    abort e.message
  end

  # example:
  # rails setup:complete_student_surveys COUNT=20 OWNER_EMAIL=owner@example.com LOCATION=London EMAIL_PREFIX=london DRY_RUN=false
  desc 'Automatically complete a bunch of student surveys'
  task complete_student_surveys: :environment do
    Development::SurveyResponsesGenerator.new(
      count: ENV['COUNT'],
      owner_email: ENV['OWNER_EMAIL'],
      location: ENV['LOCATION'],
      survey_response_type: 'student',
      dry_run: ENV['DRY_RUN'] != 'false'
    ).call
  rescue => e
    abort e.message
  end
end
