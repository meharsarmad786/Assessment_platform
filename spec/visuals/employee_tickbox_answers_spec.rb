require 'rails_helper'

RSpec.describe 'Employee tickbox answers', :js, :visual, type: :feature do
  let!(:self_assessment_answer) { create(:answer, :progress2) }
  let!(:answer) { create(:answer, :tick) }
  let(:assessment) { answer.submission.assessment }
  let(:organisation) { create(:organisation, :school, :complete_with_info2) }
  let(:question) { answer.question }
  let(:answer2) { create(:answer, :tick, question: question) }
  let(:survey) { assessment.employee_survey }

  before do
    # Line up question and assessment surveys
    question.section.update(survey: survey)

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
    resize_to 1920, 1200 do
      # This is the link title, not the copy. The copy is identical to the
      # self assessment widget.
      click_link 'View full employee results'

      find("#expand-section-#{question.section.number}-question-scores").click
      expect(page).to have_text(question.title)
      find("#expand-#{question.id}").click
      expect(page).to have_text(question.options.first)

      page.percy_snapshot page, name: RSpec.current_example.description
    end
  end
end
