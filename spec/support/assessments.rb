# Completes a section of a self-assessment, for feature tests.
def complete_self_assessment_section(section)
  section.questions.each do |question|
    page.choose("answers_#{question.id}_yes")
  end
end

def complete_likert_section(section)
  section.questions.each do |question|
    page.choose("answers_#{question.id}_value_agree")
  end
end

# Safe way to trigger assessment closure. Assumes you're on the dashboard
def close_assessment!
  Sidekiq::Testing.inline! do
    click_link 'Close Survey'
    # Wait for page to transition whilst still running Sidekiq inline.
    expect(page).to have_link 'View full employee results'
  end
end

def transition_from_setting_up_to_employee_assessment_processed(assessment)
  assessment.transition_to! :setting_up
  assessment.transition_to! :self_assessment_launched
  assessment.transition_to! :self_assessment_closed
  assessment.transition_to! :employee_assessment_launched
  assessment.transition_to! :employee_assessment_closed
  assessment.transition_to! :employee_assessment_processed
end

def launch_student_survey!(assessment)
  assessment.organisation.enable_student_surveys!
  transition_from_setting_up_to_employee_assessment_processed(assessment)
  assessment.launch_student_survey!
  assessment.reload
end

# Safe way to trigger student survey closure. Assumes you're on the dashboard
def close_student_survey!
  Sidekiq::Testing.inline! do
    click_link 'Close Survey'
    expect(page).not_to have_text 'Your Student Survey is being processed.'
    assessment.reload
  end
end

# Completes the self assessment for a org.
# Takes an organisation, an assessment, a self-assessment answer.
def complete_self_assessment(org, assessment, rep_answer)
  # Tie the assessment to the right surveys
  assessment.representative_survey = rep_answer.question.section.survey
  rep_answer.submission.result.update!(user: org.owner)

  # The user must be the organisation owner for that assessment.
  assessment.update!(organisation: org)

  # The assessment is in the employee assessment state
  assessment.transition_to! :setting_up
  assessment.transition_to! :self_assessment_launched
  rep_answer.submission.update!(submitted_at: Time.now)
  assessment.transition_to! :self_assessment_closed
  assessment.transition_to! :employee_assessment_launched
end

# Creates a completed assessment
# Takes an organisation, an assessment, a self-assessment answer and a
# employee answer.
def complete_assessment(org, assessment, rep_answer, empl_answers)
  empl_answers = [empl_answers] unless empl_answers.is_a?(Array)
  complete_self_assessment(org, assessment, rep_answer)
  # Pair the self assessment answer with the employee answer.
  # (Representative questions have corresponding employee assessment questions)
  empl_answers.each do |empl_answer|
    empl_answer.question.update!(number: rep_answer.question.number)
    empl_answer.question.section.update!(number: rep_answer.question.section.number)
    # The employee has submitted their responses
    empl_answer.submission.update!(assessment: assessment, submitted_at: Time.now)
  end

  # Tie the assessment up to the right survey. Make sure you've already tied
  # the answers up to the same question.
  assessment.update!(employee_survey: empl_answers[0].question.section.survey)

  visit '/'
  close_assessment!
end

# Completes a section of a student survey, for feature tests.
# *Only applicable to likert questions.
def complete_student_survey_section(section)
  section.questions.pluck(:id).each do |question_id|
    page.choose("answers_#{question_id}_value_agree")
  end
end
