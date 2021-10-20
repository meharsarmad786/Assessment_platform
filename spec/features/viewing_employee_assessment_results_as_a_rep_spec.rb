require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature do
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  let!(:answer) { create :answer, :progress }
  # The assessment we'll be tying stuff to
  let(:assessment) { answer.submission.assessment }
  # We'll move the assessment so it's owned by this org
  let(:organisation) { create :organisation, :complete_with_info }
  let(:user) { organisation.owner }

  # Add some locations for filtering later.
  let!(:location_1) { create :location, :with_representative, name: 'London', assessment: assessment }
  let!(:location_2) { create :location, name: 'Glasgow', assessment: assessment }
  # Get the rep for the locations.
  let!(:rep) do
    rep = location_1.representative
    rep.update!(confirmed_at: Time.now)
    location_2.update!(representative: rep)
    return rep
  end

  let!(:likert_answer_1) { create :answer, :likert }
  let!(:likert_answer_2) { create :answer, :likert, question: likert_answer_1.question }

  let!(:tick_answer_1) { create :answer, :tick }
  let!(:tick_answer_2) { create :answer, :tick, question: tick_answer_1.question }

  before do
    # The user must be the organisation owner for that assessment.
    assessment.update!(organisation: organisation)
    # The assessment is in the employee assessment state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update!(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched

    assessment.employee_survey = likert_answer_1.question.section.survey
    tick_answer_1.question.section.update!(survey: likert_answer_1.question.section.survey)
    tick_answer_2.question.section.update!(survey: likert_answer_1.question.section.survey)
    likert_answer_2.question.update!(number: likert_answer_1.question.number)
    likert_answer_2.question.section.update!(number: likert_answer_1.question.section.number)

    # Set the answer values
    likert_answer_1.answer_value.update!(chosen_option: :strongly_agree)
    likert_answer_1.submission.update!(
      assessment: assessment,
      location_id: location_1.id,
      submitted_at: Time.now
    )
    tick_answer_1.update!(submission: likert_answer_1.submission)

    likert_answer_2.answer_value.update!(chosen_option: :strongly_disagree)

    # Mark the tick_answers and selected for `tick_answer_2`.
    options_hash = tick_answer_2.answer_value.options
    new_answer_values = options_hash.each_with_object({}) { |(k, _), h| h[k] = 1 }
    tick_answer_2.answer_value.update!(options: new_answer_values)
    likert_answer_2.submission.update!(
      assessment: assessment,
      location_id: location_2.id,
      submitted_at: Time.now
    )
    tick_answer_2.update!(submission: likert_answer_2.submission)

    sign_in_and_otp user
    visit '/'
    close_assessment!
    sign_out user
    visit '/'
  end

  context 'as a rep' do
    before do
      Capybara.current_session.current_window.resize_to(1440, 900)
      sign_in rep.reload
      visit '/'
      click_link(title: 'View full employee results')
    end

    it 'only shows one locations results', js: true do
      expect(page).to have_content location_1.name

      within "#bar-section-#{likert_answer_2.question.section.id}" do
        # This text is what you expect when you have 1 strongly agree response.
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      end

      # Check that the likert question results match as well
      find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      within "#test-question-#{likert_answer_2.question.id}" do
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      end

      # Check that the question results match as well
      find("#expand-section-#{tick_answer_2.question.section.number}-question-scores").click
      # # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      find("#test-question-#{tick_answer_2.question.id}").click
      within "#test-question-#{tick_answer_2.question.id}-option-0" do
        expect(page).to have_css('span', text: '0')
      end

      click_button location_1.name
      expect(page).not_to have_content 'Overall'
      click_link location_2.name

      within "#bar-section-#{likert_answer_2.question.section.id}" do
        # This text is what you expect when you have 1 strongly disagree response.
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      end

      # Check that the expanded results match too
      find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      within "#test-question-#{likert_answer_2.question.id}" do
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      end

      # Check that the question results match as well
      find("#expand-section-#{tick_answer_2.question.section.number}-question-scores").click
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      find("#test-question-#{tick_answer_2.question.id}").click
      within "#test-question-#{tick_answer_2.question.id}-option-0" do
        expect(page).to have_css('span', text: '100')
      end
    end
  end
end
