require 'rails_helper'

RSpec.describe 'Employee tickbox answers', :js, :visual, type: :feature do
  let!(:self_assessment_answer) { create(:answer, :progress) }
  let!(:answer) { create(:answer, :tick) }
  let(:assessment) { answer.submission.assessment }
  let(:organisation) { create(:organisation, :complete_with_info) }
  let(:question) { answer.question }
  let(:answer2) { create(:answer, :tick, question: question) }
  let(:survey) { question.section.survey }
  let!(:assessment_survey) { AssessmentSurvey.create(survey: survey, assessment: assessment, respondent_type: survey.respondent_type)}

  before do
    options = answer2.answer_value.options
    options.each do |key, _|
      options[key] = 1
    end
    answer2.answer_value.update!(options: options)
    answer2.submission.update(assessment: assessment, submitted_at: Time.now)

    # Pair the self assessment answers with the employee answers.
    # (Representative questions have corresponding employee assessment questions)
    answer.question.update!(number: self_assessment_answer.question.number)
    answer.question.section.update!(number: self_assessment_answer.question.section.number)
    # The user must be the organisation owner for that assessment.
    assessment.update(organisation: organisation)
    # The assessment is in the employee assessment state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched

    sign_in_and_otp organisation.owner
    visit '/'
    close_assessment!
  end

  scenario 'Employee results with tickbox answers' do
    # This is the link title, not the copy. The copy is identical to the
    # self assessment widget.
    click_link 'View full employee results'

    click_on "Expand section #{question.section.number} question scores"
    Percy.snapshot page, name: RSpec.current_example.description
  end

end
