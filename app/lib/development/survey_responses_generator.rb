module Development
  class SurveyResponsesGenerator
    SURVEY_RESPONSE_TYPE_STAFF = 'staff'.freeze
    SURVEY_RESPONSE_TYPE_STUDENT = 'student'.freeze
    VALID_SURVEY_RESPONSE_TYPES = [
      SURVEY_RESPONSE_TYPE_STAFF,
      SURVEY_RESPONSE_TYPE_STUDENT
    ].freeze

    def initialize(
      count:,
      owner_email:,
      location:,
      group: nil,
      survey_response_type:,
      email_prefix: nil,
      dry_run: true
    )
      raise 'Survey response type invalid' unless VALID_SURVEY_RESPONSE_TYPES.include?(survey_response_type)
      @survey_response_type = survey_response_type

      raise 'Pass COUNT, the number of surveys you want me to complete automatically' unless count&.match(/^\d+$/)
      @count = count.to_i

      raise 'Tell me the OWNER_EMAIL' unless owner_email.present?
      @owner = User.find_by! email: owner_email

      raise "User isn't an organisation owner" unless @owner.owner_of
      @organisation = @owner.owner_of

      raise 'Supply an EMAIL_PREFIX for all employees' if @survey_response_type == SURVEY_RESPONSE_TYPE_STAFF && email_prefix.blank?
      @email_prefix = email_prefix if @survey_response_type == SURVEY_RESPONSE_TYPE_STAFF

      @assessment = @organisation.current_assessment
      raise 'Organisation has no current assessment' unless @assessment

      case @survey_response_type
      when SURVEY_RESPONSE_TYPE_STAFF
        raise 'Assessment in the wrong state' unless @assessment.in_state? :employee_assessment_launched
      when SURVEY_RESPONSE_TYPE_STUDENT
        raise 'Assessment in the wrong state' unless @assessment.student_surveys_launched?
      end

      raise "Tell me which LOCATION (this rake task doesn't support accounts with no locations)" if @organisation.locations.any? && location.blank?
      @location = @assessment.locations.find_by_name location
      @dry_run = dry_run == true

      # groups are optional
      @group = @assessment.departments&.find_by_name group
    end

    def call
      ActiveRecord::Base.transaction do
        @count.times do |iteration|
          # Submitting a survey involves:
          #
          # 1. Creating a new in-progress submission for a participant
          # 2. Filling out all the questions. This is harder than it sounds, with
          #    unfolding optional questions particularly tricksy.
          # 3. Answering the demographic questions (again, paying careful attention
          #    to not giving invalid answers to unfolding demographics)
          # 4. Marking the submission as complete.

          # Make the participant
          participant = create_participant!(iteration: iteration)

          # Make sure there isn't (weirdly) a submission already
          if participant.has_submitted_for?(@assessment)
            # Can students get here? if so, they don't have an email...
            raise "#{participant_ref(participant)} already has a submission for the organisation's assessment"
          end

          # Make their assessment and submission (this task doesn't support
          # departments)
          survey = create_participant_survey!(participant)

          submission = Submission.create! do |s|
            s.result = survey
            s.location = @location
            s.department = @group
            s.assessment = @assessment
          end

          answer_survey_questions_for_submission!(submission)
          answer_demographics_for_survey!(survey)

          # Save all our demographic answers & mark as submitted
          survey.save!
          submission.update! submitted_at: Time.now
        end

        raise 'Not committing without DRY_RUN=false' unless @dry_run == false
      end
    end

    private

    def create_participant!(iteration:)
      case @survey_response_type
      when SURVEY_RESPONSE_TYPE_STAFF
        @email_domain ||= @organisation.permitted_domains_array.first
        @timestamp ||= Time.now.to_i

        email_address = "#{@email_prefix}+#{@timestamp}#{iteration}@#{@email_domain}"
        @organisation.employees.create! email: email_address
      when SURVEY_RESPONSE_TYPE_STUDENT
        @organisation.students.create!
      end
    end

    def create_participant_survey!(participant)
      case @survey_response_type
      when SURVEY_RESPONSE_TYPE_STAFF
        participant.staff_surveys.create!
      when SURVEY_RESPONSE_TYPE_STUDENT
        participant.student_surveys.create!
      end
    end

    def assessment_survey
      case @survey_response_type
      when SURVEY_RESPONSE_TYPE_STAFF
        @assessment.employee_survey
      when SURVEY_RESPONSE_TYPE_STUDENT
        @assessment.student_survey
      end
    end

    def answer_survey_questions_for_submission!(submission)
      # For each section...
      assessment_survey.sections.each do |section|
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
    end

    def answer_demographics_for_survey!(survey)
      case @survey_response_type
      when SURVEY_RESPONSE_TYPE_STAFF
        # We'll set these to true if our random process answers true
        answer_disability_related_demographics = false
        answer_single_parent_demographic = false

        demographics = StaffSurvey.all_demographics
        demographics.each do |demographic, options|
          # Skip optional demographics if we didn't answer in a way that means
          # we'd be shown them
          next if ['disability_declared', 'identifies_disability_as'].include?(demographic) && !answer_disability_related_demographics
          next if demographic == 'single_parent' && !answer_single_parent_demographic

          # Pick a random answer
          option = options.keys.sample
          survey[demographic] = option

          # If we've answered in a way that unfolds another demographic question,
          # save that so when we get to it we will answer it. This relies on
          # StaffSurvey#all_demographics returning demographics in
          # the order they are answered.
          if demographic == 'disability' && ['yes', 'additional_needs', 'both'].include?(option)
            answer_disability_related_demographics = true
          end
          if demographic == 'parental_status' && option == 'parent_or_guardian'
            answer_single_parent_demographic = true
          end
        end
      when SURVEY_RESPONSE_TYPE_STUDENT
        demographics = StudentSurvey.all_demographics.keys
        demographics.each do |demographic|
          survey[demographic] = StudentSurvey.send(demographic.to_s.pluralize).values.sample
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

    # Students don't have emails, so we can identify them with their IDs
    def participant_ref(participant)
      participant.respond_to?(:email) ? participant.email : participant.id
    end
  end
end
