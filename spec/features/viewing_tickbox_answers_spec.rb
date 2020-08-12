require 'rails_helper'

RSpec.describe 'Viewing tickbox answers' do
  let!(:answer) { create(:answer, :tick) }
  let(:assessment) { answer.submission.assessment }
  let(:organisation) { create(:organisation, :complete_with_info) }
  let(:question) { answer.question }

  before do
    # The user must be the organisation owner for that assessment.
    assessment.update(organisation: organisation)
    # The assessment is in the employee assessment state
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched

    sign_in organisation.owner
    visit '/'
  end

  it 'works' do
    Sidekiq::Testing.inline! { click_link 'Close Assessment' }
    visit "/assessments/#{assessment.id}/employee_results"

    question.options.each do |option|
      expect(page).to have_text(option)
    end

    within("#test-question-#{question.id}-option-0") do
      # 'cos all answers were no.
      expect(page).to have_text('0%')
    end
  end

  context 'if someone gives positive answers' do
    let(:answer2) { create(:answer, :tick, question: question) }

    before do
      options = answer2.answer_value.options
      options.each do |key, _|
        options[key] = 1
      end
      answer2.answer_value.update!(options: options)

      answer2.submission.update(assessment: assessment, submitted_at: Time.now)
    end

    it 'shows the percentage result' do
      Sidekiq::Testing.inline! { click_link 'Close Assessment' }
      visit "/assessments/#{assessment.id}/employee_results"
      within("#test-question-#{question.id}-option-0") do
        expect(page).to have_text('50%')
      end
    end
  end

end
