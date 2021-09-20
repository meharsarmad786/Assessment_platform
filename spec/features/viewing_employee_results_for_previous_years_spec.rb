require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature, js: true do
  let!(:year_old_section_title) { 'Section from a year ago' }
  let!(:current_section_title) { 'Section from this year' }

  let!(:organisation) { create(:organisation, :complete_with_info) }

  let!(:rep_answer_1) { create(:answer, :progress) }
  let!(:assessment_1) { rep_answer_1.submission.assessment }
  let!(:employee_answer_1) { create(:answer, :likert) }

  let!(:rep_answer_2) { create(:answer, :progress) }
  let!(:assessment_2) { rep_answer_2.submission.assessment }
  let!(:employee_answer_2) { create(:answer, :likert) }

  # For testing comparing employee results, we really need a mega amount of
  # employee answers to deal with.
  #
  # We need:
  #  - Some negative _and_ positive demographics in both assessments
  #      So we can test that top 3 / bottom 3 is in the right order in the
  #      two different tabs
  #  - Some demographics that overlap (in both directions)
  #      So we can test that the results line up
  #  - Some demographics that don't overlap (in both directions)
  #      So we can test that we show a message about this
  #  - Some answers across multiple questions in one old section
  #      So we can test that we aggregate answers correctly against older
  #      assessments.
  #
  # This is painful.

  before do
    # Give the first assessment an old created_at date
    assessment_1.update!(created_at: 1.year.ago)
    # Associate the assessment with the org.
    assessment_1.update!(organisation: organisation)
    employee_answer_1.answer_value.update!(chosen_option: :strongly_disagree)
    employee_answer_2.answer_value.update!(chosen_option: :strongly_agree)
    employee_answer_2.question.update!(old_question: employee_answer_1.question)

    sign_in_and_otp organisation.owner
    complete_assessment(organisation, assessment_1, rep_answer_1, employee_answer_1)
    complete_assessment(organisation, assessment_2, rep_answer_2, employee_answer_2)

    employee_answer_1.question.section.update!(title: year_old_section_title)
    employee_answer_2.question.section.update!(title: current_section_title)

    visit "/assessments/#{assessment_2.id}/employee_results"
  end

  it 'can toggle between previous results' do
    expect(page).to have_content current_section_title
    click_button assessment_2.created_at.year.to_s
    click_link assessment_1.created_at.year.to_s
    expect(current_path).to eq "/assessments/#{assessment_1.id}/employee_results"
    expect(page).to have_content year_old_section_title
    click_button assessment_1.created_at.year.to_s
    click_link assessment_2.created_at.year.to_s
    expect(current_path).to eq "/assessments/#{assessment_2.id}/employee_results"
    expect(page).to have_content current_section_title
  end

  context 'viewing the results year-on-year' do
    it 'can navigate to page with the drop down' do
      visit "/assessments/#{assessment_1.id}/employee_results"
      click_button assessment_1.created_at.year.to_s
      click_link 'Year-on-year'
      expect(current_path).to eq "/assessments/#{assessment_1.id}/employee_results/comparisons"
    end

    it 'shows the most recent assessment section titles' do
      visit "/assessments/#{assessment_1.id}/employee_results/comparisons"
      expect(page).to have_content current_section_title
    end

    it 'shows the results for sections side by side' do
      visit "/assessments/#{assessment_1.id}/employee_results/comparisons"
      within "#test-section-number-#{employee_answer_2.question.section.id}-previous" do
        expect(page).to have_content(assessment_1.created_at.year)
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      end
      within "#test-section-number-#{employee_answer_2.question.section.id}-current" do
        expect(page).to have_content(assessment_2.created_at.year)
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      end
    end

    it 'shows the results for questions side by side' do
      visit "/assessments/#{assessment_1.id}/employee_results/comparisons"
      # Check that the expanded results match
      click_button "Expand section #{employee_answer_2.question.section.number} question scores"
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      within "#test-question-#{employee_answer_1.question.id}-previous" do
        expect(page).to have_content(assessment_1.created_at.year)
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      end
      within "#test-question-#{employee_answer_2.question.id}-current" do
        expect(page).to have_content(assessment_2.created_at.year)
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      end
    end

    context 'if there is no old question' do
      before do
        employee_answer_2.question.update!(old_question: nil)
      end

      it 'shows the results for sections side by side' do
        visit "/assessments/#{assessment_1.id}/employee_results/comparisons"
        within "#test-section-number-#{employee_answer_2.question.section.id}-previous" do
          expect(page).to have_content('No equivalent past question')
          expect(page).to_not have_css('.test-colour-bar', visible: :hidden)
        end
        within "#test-section-number-#{employee_answer_2.question.section.id}-current" do
          expect(page).to have_content(assessment_2.created_at.year)
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end
      end

      it 'shows the a message if there is no old question for questions side by side' do
        visit "/assessments/#{assessment_1.id}/employee_results/comparisons"
        # Check that the expanded results match
        click_button "Expand section #{employee_answer_2.question.section.number} question scores"
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'
        within '#test-question--previous' do
          expect(page).to have_content(assessment_1.created_at.year)
          expect(page).to have_content('No equivalent past question')
          expect(page).to_not have_css('.test-colour-bar', visible: :hidden)
        end
        within "#test-question-#{employee_answer_2.question.id}-current" do
          expect(page).to have_content(assessment_2.created_at.year)
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end
      end
    end
  end
end
