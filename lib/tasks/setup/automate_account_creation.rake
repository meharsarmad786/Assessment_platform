namespace :setup do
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
            answer_tick_question!(answer, question)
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

  desc 'Automatically complete a bunch of staff surveys'
  task complete_employee_surveys: :environment do
    abort 'Pass COUNT, the number of surveys you want me to complete automatically' unless ENV['COUNT']&.match(/^\d+$/)
    abort "Tell me which LOCATION (this rake task doesn't support accounts with no locations)" unless ENV['LOCATION'].present?
    abort 'Tell me the OWNER_EMAIL' unless ENV['OWNER_EMAIL'].present?
    abort 'Supply an EMAIL_PREFIX for all employees' unless ENV['EMAIL_PREFIX'].present?

    owner = User.find_by! email: ENV['OWNER_EMAIL']
    organisation = owner.owner_of
    abort "User isn't an organisation owner" unless organisation

    assessment = organisation.current_assessment
    abort 'Organisation has no current assessment' unless assessment

    abort 'Assessment in the wrong state' unless assessment.in_state? :employee_assessment_launched

    location = assessment.locations.find_by! name: ENV['LOCATION']

    ActiveRecord::Base.transaction do
      email_domain = organisation.permitted_domains_array.first
      # To avoid clashes with employee emails when running this more than once
      # for the same organisation
      timestamp = Time.now.to_i
      ENV['COUNT'].to_i.times do |iteration|
        # Submitting a survey involves:
        #
        # 1. Creating a new in-progress submission for an employee
        # 2. Filling out all the questions. This is harder than it sounds, with
        #    unfolding optional questions particularly tricksy.
        # 3. Answering the demographic questions (again, paying careful attention
        #    to not giving invalid answers to unfolding demographics)
        # 4. Marking the submission as complete.

        employee_email = "#{ENV["EMAIL_PREFIX"]}+#{timestamp}#{iteration}@#{email_domain}"

        # Make the employee
        employee = organisation.employees.create! email: employee_email
        # Make sure there isn't (weirdly) a submission already
        if employee.has_submitted_for?(assessment)
          abort "#{employee_email} already has a submission for the organisation's assessment"
        end

        # Make their assessment and submission (this task doesn't support
        # departments)
        employee_assessment = employee.staff_surveys.create!
        submission = Submission.create! do |s|
          s.result = employee_assessment
          s.location = location
          s.assessment = assessment
        end

        # For each section...
        assessment.employee_survey.sections.each do |section|
          # Get all top-level questions (we'll answer child questions depending
          # on our random answer)
          section.questions.roots.each do |question|
            answer = answer_question!(submission, question)
            next unless answer

            randomly_comment_on! answer

            answer.save!

            # If the question has child questions, we need to decide whether to
            # answer them.
            next unless (question.likert? || question.likert_na?) && question.child_questions.any?

            answer_if_value_is = question.reverse_score? ? ['strongly_agree', 'agree'] : ['strongly_disagree', 'disagree']
            should_answer_child_questions = answer_if_value_is.include? answer.answer_value.chosen_option
            next unless should_answer_child_questions

            question.child_questions.each do |child_question|
              # Child questions are all optional so only a 50:50 chance we'll
              # answer any. That's probably fine
              answer = answer_question!(submission, child_question)
              next unless answer

              randomly_comment_on! answer
              answer.save!
            end
          end
        end

        case assessment.employee_survey.demographics_version
        when 'v1'
          answer_v1_demographics! employee_assessment
        when 'v2'
          answer_v2_demographics! employee_assessment
        end

        # Save all our demographic answers & mark as submitted
        employee_assessment.save!
        submission.update! submitted_at: Time.now
      end

      abort 'Not committing without DRY_RUN=false' unless ENV['DRY_RUN'] == 'false'
    end
  end

  def answer_v1_demographics!(employee_assessment)
    # A lot easier than answering v2 ones; no optional demographics!
    demographics = StaffSurvey.demographics_by_version 'v1'
    demographics.each do |demographic, options|
      # Pick a random answer
      option = options.keys.sample
      employee_assessment[demographic] = option
    end
  end

  def answer_v2_demographics!(employee_assessment)
    # We'll set these to true if our random process answers true
    answer_disability_related_demographics = false
    answer_single_parent_demographic = false

    demographics = StaffSurvey.demographics_by_version 'v2'
    demographics.each do |demographic, options|
      # Skip optional demographics if we didn't answer in a way that means
      # we'd be shown them
      next if ['disability_declared', 'identifies_disability_as'].include?(demographic) && !answer_disability_related_demographics
      next if demographic == 'single_parent' && !answer_single_parent_demographic

      # Pick a random answer
      option = options.keys.sample
      employee_assessment[demographic] = option

      # If we've answered in a way that unfolds another demographic question,
      # save that so when we get to it we will answer it. This relies on
      # StaffSurvey#v2 returning demographics in the order they are
      # answered.
      if demographic == 'disability' && ['yes', 'additional_needs', 'both'].include?(option)
        answer_disability_related_demographics = true
      end
      if demographic == 'parental_status' && option == 'parent_or_guardian'
        answer_single_parent_demographic = true
      end
    end
  end

  # Returns the answer for inspection to decide what to do next.
  def answer_question!(submission, question)
    case question.response_type
    when 'tick'
      # Keep tick answers simple for now. May need to come back and add
      # some random comments, but might be able to get away without...
      answer = submission.answers.new(question: question)
      answer_tick_question!(answer, question)
    when 'likert', 'likert_na'
      # If the question is optional, 50:50 chance we'll answer...
      return if !question.required? && rand(2).zero?

      answer = submission.answers.new(question: question)
      answer_likert_question!(answer, question)
    end
  end

  def answer_tick_question!(answer, question)
    # Pick some random options
    chosen_options = question.options.each_with_object({}) do |option, acc|
      acc[option] = rand(2)
    end
    answer.answer_value = AnswerValueCreators::AnswerValueCreator.new(question, { 'options' => chosen_options }, answer).call
    answer
  end

  def answer_likert_question!(answer, question)
    case question.response_type
    when 'likert'
      answer.answer_value = AnswerValueCreators::AnswerValueCreator.new(question, { 'value' => rand(5) }, answer).call
    when 'likert_na'
      answer.answer_value = AnswerValueCreators::AnswerValueCreator.new(question, { 'value' => rand(6) }, answer).call
    end
    answer
  end

  def randomly_comment_on!(answer)
    comments = [
      'This is important to me.',
      'Not happy in this area.',
      'Really key topic for me.',
      "I'd love to see more focus on this.",
      'Such an important question to ask.',
      'This area needs focus here I feel.',
      'This is an area for growth here.'
    ].freeze

    # 0.5% chance of adding a comment
    return unless rand(200).zero?

    answer.comment = comments.sample
  end
end
