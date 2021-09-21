require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature, js: true do
  let!(:year_old_section_title) { 'Section from a year ago' }
  let!(:current_section_title) { 'Section from this year' }

  let!(:organisation) { create(:organisation, :complete_with_info) }

  let!(:rep_answer_1) { create(:answer, :progress) }
  let!(:assessment_1) { rep_answer_1.submission.assessment }
  let!(:employee_answer_2020_a) { create(:answer, :likert) }
  let!(:employee_answer_2020_b) { create(:answer, :likert) }

  let!(:rep_answer_2) { create(:answer, :progress) }
  let!(:assessment_2) { rep_answer_2.submission.assessment }
  let!(:employee_answer_2021_a) { create(:answer, :likert) }
  let!(:employee_answer_2021_b) { create(:answer, :likert) }

  let!(:question_2020) { employee_answer_2020_a.question }
  let!(:question_2021) { employee_answer_2021_a.question }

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

  # Define some demographic profiles.
  # 2020 Man (will agree)
  let(:demograhic_a) do
    {
      sex: 0,
      gender: 0,
      sexuality: 0,
      religion: 0,
      parental_status: 3,
      disability: 1,
      belief_in_equal_opportunities: 0,
      ethnic_group: 0
    }
  end

  # 2020 Woman (will disagree)
  let(:demograhic_a) do
    {
      sex: 1,
      gender: 0,
      sexuality: 0,
      religion: 0,
      parental_status: 3,
      disability: 1,
      belief_in_equal_opportunities: 0,
      ethnic_group: 0
    }
  end

  # These 2021 demographic profiles are incomplete. That's OK! We don't
  # enforce any kind of column presence and the system works without it.
  # 2021 Woman (will agree)
  let(:demograhic_a) do
    {
      sex: 1,
      gender: 7,
      sexuality: 0,
      religion: 0,
      parental_status: 3,
      disability: 1,
      ethnic_group: 19
    }
  end

  # 2021 Intersex (will disagree)
  let(:demograhic_a) do
    {
      sex: 3,
      gender: 7,
      sexuality: 0,
      religion: 0,
      parental_status: 3,
      disability: 1,
      ethnic_group: 19
    }
  end

  before do
    # Give the first assessment an old created_at date
    assessment_1.update!(created_at: 1.year.ago)
    # Associate the assessment with the org.
    assessment_1.update!(organisation: organisation)

    # Sort out how our employees feel.
    employee_answer_2020_a.answer_value.update!(chosen_option: :strongly_agree)
    employee_answer_2020_b.answer_value.update!(chosen_option: :strongly_disagree)
    employee_answer_2021_a.answer_value.update!(chosen_option: :strongly_agree)
    employee_answer_2021_b.answer_value.update!(chosen_option: :strongly_disagree)
    # Join employee answers to the same questions
    employee_answer_2020_b.update!(question: question_2020)
    employee_answer_2021_b.update!(question: question_2021)
    # Join 2021 question up to 2020
    employee_answer_2021_a.question.update!(old_question: question_2020)
    # Give 'em deterministic section titles.
    question_2020.section.update!(title: year_old_section_title)
    question_2021.section.update!(title: current_section_title)

    sign_in_and_otp organisation.owner

    # Finish the assessments
    complete_assessment(organisation, assessment_1, rep_answer_1, [employee_answer_2020_a, employee_answer_2020_b])
    complete_assessment(organisation, assessment_2, rep_answer_2, [employee_answer_2021_a, employee_answer_2021_b])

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
      click_button assessment_2.created_at.year.to_s
      click_link 'Year-on-year'
      expect(current_path).to eq "/assessments/#{assessment_2.id}/employee_results/comparisons"
    end

    it 'shows the most recent assessment section titles' do
      visit "/assessments/#{assessment_2.id}/employee_results/comparisons"
      expect(page).to have_content current_section_title
    end

    it 'shows the results for sections side by side' do
      visit "/assessments/#{assessment_2.id}/employee_results/comparisons"
      within "#test-section-number-#{employee_answer_2021_a.question.section.id}-previous" do
        expect(page).to have_content(assessment_1.created_at.year)
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      end
      within "#test-section-number-#{employee_answer_2021_a.question.section.id}-current" do
        expect(page).to have_content(assessment_2.created_at.year)
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      end
    end

    it 'shows the results for questions side by side' do
      visit "/assessments/#{assessment_2.id}/employee_results/comparisons"
      # Check that the expanded results match
      click_button "Expand section #{employee_answer_2021_a.question.section.number} question scores"
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      within "#test-question-#{employee_answer_2021_a.question.id}-previous" do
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
