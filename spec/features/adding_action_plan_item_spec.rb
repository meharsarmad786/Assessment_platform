require 'rails_helper'

RSpec.feature 'Adding action plan item', type: :feature, js: true do
  let!(:organisation) { create(:organisation, :complete_with_info) }

  let!(:rep_answer) { create(:answer, :progress) }
  let!(:assessment) { rep_answer.submission.assessment }
  let!(:employee_answer) { create(:answer, :likert) }

  let!(:recommendation) { create :recommendation, question: employee_answer.question }

  before do
    assessment.update!(organisation: organisation)
    sign_in_and_otp organisation.owner
    complete_assessment(organisation, assessment, rep_answer, employee_answer)

    visit '/assessments/#{assessment.id}/employee_results'
    find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
    find('.js-test-reveal-question-details').click
  end

  it 'can be done from the employee results page' do
    click_button 'Add to plan'
    # Improve this when we have new button state styles
    sleep 0.5
    click_link 'Action Plan'
    expect(page).to have_content recommendation.title
  end
end
