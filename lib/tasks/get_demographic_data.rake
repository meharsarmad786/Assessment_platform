namespace :demographics do
  desc 'get demographic data for an organisation'
  task get_demographic_data: :environment do
    $stdout.print "Enter org ID "
    org_id = $stdin.gets
    org_id.strip!
    org = Organisation.find_by(id: org_id.to_i)
    if org.nil?
      $stdout.print "Org not found"
    else
      # get org assessment
      org_assessment = org.assessments.first
      # get demographic versions
      demographics_version = org_assessment.employee_survey.demographics_version
      # set demographics
      demographics = EmployeeAssessment.demographics_by_version(demographics_version)
      # create a new hash and remove values. this is to count number of each demographic
      org_demos = demographics.deep_transform_values{ 0 }
      # get the survey for the assessment
      survey = org_assessment.surveys.where(respondent_type: 'employee').first
      # Get the first question
      question = survey.questions.first
      # get the aggregated answers for the assessment
      aggregated_answers = AggregatedAnswer.where(assessment_id: org_assessment.id)
      # get the aggregated answers for the first question
      first_question_answers = aggregated_answers.where(question: question)
      # find the total number of resonses
      total_responses = first_question_answers.sum('num_of_responses')

      first_question_answers.each do |answers|
        demographics.keys.each do |key|
          key_value = demographics[key].key(answers[key.to_sym])
          org_demos[key][key_value] += answers.num_of_responses
        end
      end
    end
    $stdout.print org_demos
  end
end