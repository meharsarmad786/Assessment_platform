desc 'Get demographic data for an organisation. Pass an ORG_ID'
task get_demographic_data: :environment do
  abort 'Set an AGGREGATED_ANSWERS_SCOPE as staff or student.' unless AggregatedAnswer::SCOPES.map(&:to_s).include? ENV.fetch('AGGREGATED_ANSWERS_SCOPE')
  aggregated_answers_scope = ENV.fetch('AGGREGATED_ANSWERS_SCOPE')

  org_id = ENV.fetch('ORG_ID')
  select_assessment = ENV.fetch('SELECT_ASSESSMENT', false) == 'true'
  org = Organisation.find_by!(id: org_id)

  # get all available assessments for the organisation
  assessments = org.assessments

  # TODO: this "feature" is not easily accessible via the generate_demographics_csv script
  # FWIW, it's usually going to be acceptable to take the most recent assessment
  # if there are many assessments, select one
  if select_assessment && assessments.count > 0
    # list the assessment dates and ask for the number they want to process for
    list_assessments(assessments)
    # get their choice
    org_assessment = select_assessment(assessments)
  else
    # take newest assessment
    org_assessment = assessments.order(created_at: :desc).first
  end

  # set demographics
  demographics = if aggregated_answers_scope == 'staff'
    StaffSurvey.all_demographics
  else
    StudentSurvey.all_demographics
  end
  # create a new hash and remove values. this is to count number of each demographic
  org_demos = demographics.deep_transform_values { 0 }
  # get the survey for the assessment
  survey = org_assessment.surveys.where(
    respondent_type: aggregated_answers_scope == 'staff' ? 'employee' : 'student'
  ).first
  # Get the first required question
  question = survey.questions.where(required: true).first
  # get the aggregated answers for the assessment
  aggregated_answers = AggregatedAnswer.send(aggregated_answers_scope).where(assessment_id: org_assessment.id)
  # get the aggregated answers for the first question
  first_question_answers = aggregated_answers.where(question: question)
  # find the total number of resonses
  # total_responses = first_question_answers.sum('num_of_responses')

  first_question_answers.each do |answers|
    demographics.keys.each do |key|
      key_value = demographics[key].key(answers[key.to_sym])
      # Had some weird blank values in testing...
      next unless org_demos[key][key_value]
      org_demos[key][key_value] += answers.num_of_responses
    end
  end

  # Transform to CSV. Headers are Demographic, Demographic Answer, Count of Responses
  csv = []
  csv << ['Demographic', 'Answer', 'Count of responses']
  org_demos.each do |demographic, answers|
    answers.each do |answer, count|
      answer_i18n_key_base = "survey_results.#{demographic}.#{answer}"
      # Also try without survey_results prefix as fallback (for newer demographics)
      fallback_key = "#{demographic}.#{answer}"
      
      translated_answer = begin
        # Try the primary translation key first
        translation = I18n.t(answer_i18n_key_base, default: nil, raise: false)
        # Check if translation is missing
        if translation.nil? || translation.to_s.start_with?('Translation missing')
          # Try the fallback key without survey_results prefix
          translation = I18n.t(fallback_key, default: nil, raise: false)
          if translation.nil? || translation.to_s.start_with?('Translation missing')
            'No data'
          else
            translation
          end
        else
          translation
        end
      rescue I18n::MissingTranslationData, I18n::MissingInterpolationArgument
        'No data'
      end
      
      csv << [
        demographic.to_s.humanize,
        translated_answer,
        count
      ]
    end
  end
  puts csv.map(&:to_csv)

  private

  def list_assessments(assessments)
    puts 'Assessments:'
    assessments.each_with_index do |assessment, index|
      state = assessment.assessment_transitions&.last&.to_state&.upcase || 'UNKNOWN'

      line_output = [
        "#{index + 1})",
        "(Date: #{assessment.created_at.strftime("%m/%d/%Y")})",
        "(State: #{state})",
        "(Respondents: #{assessment.num_of_respondents})"
      ]
      puts line_output.join(' ')
    end
  end

  def select_assessment(assessments)
    puts 'Please select the assessment you would like to get demographic data for (enter the item number):'
    index = STDIN.gets.to_i - 1
    assessments[index]
  rescue
    abort 'Invalid assessment number.'
  end
end
