require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature, js: true do
  # These tests require the year to be 2021.
  before do
    travel_to Time.local(2021)
  end

  after do
    travel_back
  end

  let!(:year_old_section_title) { 'Section from a year ago' }
  let!(:current_section_title) { 'Section from this year' }

  let!(:organisation) { create(:organisation, :complete_with_info) }

  # I know these variable names won't age well, but the tests should still work
  # as the years progress...
  let!(:rep_answer_1) { create(:answer, :progress) }
  let!(:assessment_1) { rep_answer_1.submission.assessment }
  let!(:employee_answer_2020_a) { create(:answer, :likert) }
  let!(:employee_answer_2020_b) { create(:answer, :likert) }

  # An extra answer with an extra question so we can test aggregating section
  # data works OK
  let!(:employee_answer_2020_alt_question) { create(:answer, :likert) }

  let!(:rep_answer_2) { create(:answer, :progress) }
  let!(:assessment_2) { rep_answer_2.submission.assessment }
  let!(:employee_answer_2021_a) { create(:answer, :likert) }
  let!(:employee_answer_2021_b) { create(:answer, :likert) }

  # As above
  let!(:employee_answer_2021_alt_question) { create(:answer, :likert) }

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
  let(:demographic_a) do
    {
      sex: StaffSurvey.sexes[:man],
      gender: StaffSurvey.genders[:matches_assignment_at_birth],
      sexuality: StaffSurvey.sexualities[:lgbq],
      religion: StaffSurvey.religions[:none],
      parental_status: StaffSurvey.parental_statuses[:none],
      disability: StaffSurvey.disabilities[:no],
      socio_economic_status: StaffSurvey.socio_economic_statuses[:never_lower],
      ethnic_group: StaffSurvey.ethnic_groups[:white_any],
      age: StaffSurvey.ages[:prefer_not_to_say]
    }
  end

  # 2020 Woman (will disagree)
  let(:demographic_b) do
    {
      sex: StaffSurvey.sexes[:woman],
      gender: StaffSurvey.genders[:matches_assignment_at_birth],
      sexuality: StaffSurvey.sexualities[:lgbq],
      religion: StaffSurvey.religions[:none],
      parental_status: StaffSurvey.parental_statuses[:none],
      disability: StaffSurvey.disabilities[:no],
      socio_economic_status: StaffSurvey.socio_economic_statuses[:never_lower],
      ethnic_group: StaffSurvey.ethnic_groups[:white_any],
      age: StaffSurvey.ages[:prefer_not_to_say]
    }
  end

  # These 2021 demographic profiles are incomplete. That's OK! We don't
  # enforce any kind of column presence and the system works without it.
  # 2021 Woman (will agree)
  let(:demographic_c) do
    {
      sex: StaffSurvey.sexes[:woman],
      gender: StaffSurvey.genders[:non_binary],
      sexuality: StaffSurvey.sexualities[:lgbq],
      religion: StaffSurvey.religions[:none],
      parental_status: StaffSurvey.parental_statuses[:none],
      disability: StaffSurvey.disabilities[:no],
      ethnic_group: StaffSurvey.ethnic_groups[:asian_or_asian_british],
      age: StaffSurvey.ages[:prefer_not_to_say]
    }
  end

  # 2021 Intersex (will disagree)
  let(:demographic_d) do
    {
      sex: StaffSurvey.sexes[:intersex],
      gender: StaffSurvey.genders[:non_binary],
      sexuality: StaffSurvey.sexualities[:lgbq],
      religion: StaffSurvey.religions[:none],
      parental_status: StaffSurvey.parental_statuses[:none],
      disability: StaffSurvey.disabilities[:no],
      ethnic_group: StaffSurvey.ethnic_groups[:asian_or_asian_british],
      age: StaffSurvey.ages[:prefer_not_to_say]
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
    employee_answer_2020_alt_question.answer_value.update!(chosen_option: :strongly_disagree)
    employee_answer_2021_a.answer_value.update!(chosen_option: :strongly_agree)
    employee_answer_2021_b.answer_value.update!(chosen_option: :strongly_disagree)
    employee_answer_2021_alt_question.answer_value.update!(chosen_option: :strongly_disagree)

    # Join employee answers to the same questions
    employee_answer_2020_b.update!(question: question_2020)
    employee_answer_2021_b.update!(question: question_2021)
    # Except the alternate question, which should just be joined to the same
    # section. But only for 2021; for 2020 we want to see it get pulled in to
    # this section even though it doesn't below there.
    employee_answer_2021_alt_question.question.update!(section: question_2021.section)
    # Needs to be part of the right survey at least (this killed me for like...
    # an hour. I'm sorry future devs who have to deal with these tests).
    # :sob:
    employee_answer_2020_alt_question.question.section.update(survey: question_2020.section.survey)

    # Join 2021 question up to 2020
    employee_answer_2021_a.question.update!(old_question: question_2020)
    employee_answer_2021_alt_question.question.update!(old_question: employee_answer_2020_alt_question.question)

    # Give 'em deterministic section titles.
    question_2020.section.update!(title: year_old_section_title)
    question_2021.section.update!(title: current_section_title)

    # Sort out their demographics
    [
      [employee_answer_2020_a, demographic_a],
      [employee_answer_2020_b, demographic_b],
      [employee_answer_2021_a, demographic_c],
      [employee_answer_2021_b, demographic_d]
    ].each do |answer, demographic|
      answer.submission.result.update!(demographic)
    end

    sign_in_and_otp organisation.owner

    # Manually submit the alternate question answer; the helper above is
    # designed to join self-assessment questions to employee questions which
    # breaks for this second question.
    employee_answer_2020_alt_question.submission.update!(assessment: assessment_1, submitted_at: Time.now)
    employee_answer_2021_alt_question.submission.update!(assessment: assessment_2, submitted_at: Time.now)

    # Finish the assessments
    complete_assessment(organisation, assessment_1, rep_answer_1, [employee_answer_2020_a, employee_answer_2020_b])
    complete_assessment(organisation, assessment_2, rep_answer_2, [employee_answer_2021_a, employee_answer_2021_b])

    visit "/assessments/#{assessment_2.id}/survey_results/staff"
  end

  it 'can toggle between previous results' do
    expect(page).to have_content current_section_title
    click_button assessment_2.created_at.year.to_s
    click_link assessment_1.created_at.year.to_s
    expect(current_path).to eq "/assessments/#{assessment_1.id}/survey_results/staff"
    expect(page).to have_content year_old_section_title
    click_button assessment_1.created_at.year.to_s
    click_link assessment_2.created_at.year.to_s
    expect(current_path).to eq "/assessments/#{assessment_2.id}/survey_results/staff"
    expect(page).to have_content current_section_title
  end

  context 'viewing the results year-on-year' do
    # Lots of expectations within one test to keep this file from being super
    # slow.
    it 'works', js: true do
      resize_to 1_920, 4000 do
        click_button assessment_2.created_at.year.to_s
        click_link 'Year-on-year'

        expect(current_path).to eq "/assessments/#{assessment_2.id}/survey_results/staff/comparisons"
        expect(page).to have_css('.comparison-score-bar-area')

        # Expand section
        find("#expand-section-#{employee_answer_2021_a.question.section.number}-question-scores").click
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'

        # Shows section results side-by-side
        within "#test-section-number-#{employee_answer_2021_a.question.section.id}-0" do
          expect(page).to have_content(assessment_1.created_at.year)
          # one question is 50:50, another is 100% negative, 3 answers in total
          # so 33/67 split.
          #
          # Questions are from different sections, but aggregation still works
          # (if this test passes).
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-67-67')
        end
        within "#test-section-number-#{employee_answer_2021_a.question.section.id}-1" do
          expect(page).to have_content(assessment_2.created_at.year)
          # As above but all the questions are in the same section
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-67-67')
        end

        # Check question results are shown
        within "#test-question-#{question_2021.id}-0" do
          expect(page).to have_content(assessment_1.created_at.year)
          # Same as section level; only one question
          # TODO: Maybe we need two questions to test aggregating section results
          # works?
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end
        within "#test-question-#{question_2021.id}-1" do
          expect(page).to have_content(assessment_2.created_at.year)
          # As above
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end

        # Expand question.
        find("#expand-#{question_2021.id}").click
        # Wait for it to load (helps to avoid random failures)
        expect(page).not_to have_text 'Loading...'

        # Check Top 3 / Bottom 3 (current year)
        # Intersex answered 50% negative in 2021, with no comparable data in 2020
        within '.test-comparison-bar-index-0-sex-intersex' do
          expect(page).to have_text 'No comparable data'
        end
        within '.test-comparison-bar-index-1-sex-intersex' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
        end

        # All racially marginalised groups answered 50% negative in 2021, with no comparable data in 2020
        within '.test-comparison-bar-index-0-ethnic_group-asian_or_asian_british[data-label="marginalised"]' do
          expect(page).to have_text 'No comparable data'
        end
        within '.test-comparison-bar-index-1-ethnic_group-asian_or_asian_british[data-label="marginalised"]' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end

        # Asian answered 50% negative in 2021, with no comparable data in 2020
        within '.test-comparison-bar-index-0-ethnic_group-asian_or_asian_british[data-label="asian_or_asian_british"]' do
          expect(page).to have_text 'No comparable data'
        end
        within '.test-comparison-bar-index-1-ethnic_group-asian_or_asian_british[data-label="asian_or_asian_british"]' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end

        ## Test Top 3 / Bottom 3 (2020)
        click_on "Top 3 / Bottom 3 (#{assessment_1.created_at.year})"
        # As above, but now it's in the bottom 3.
        # Not a perfect test I guess.

        # Not parents
        within '.test-comparison-bar-index-0-parental_status-none' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end
        within '.test-comparison-bar-index-1-parental_status-none' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end

        # White isn't in 2021.
        within '.test-comparison-bar-index-0-ethnic_group-white_any' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end
        within '.test-comparison-bar-index-1-ethnic_group-white_any' do
          expect(page).to have_text 'No comparable data'
        end

        # Man isn't in 2021.
        within '.test-comparison-bar-index-0-sex-man' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end
        within '.test-comparison-bar-index-1-sex-man' do
          expect(page).to have_text 'No comparable data'
        end

        ## Test Top 3 / Bottom 3 (2021) filters
        # This is the assessment where filtering is enabled for this question
        click_on "Top 3 / Bottom 3 (#{assessment_2.created_at.year})"

        all_filter = all('.test-filter-all', obscured: false).first
        # Test 'All' filter is checked by default
        expect(all_filter.checked?).to be true

        # Test clicking 1 filter works
        # Women should be displayed initially
        expect(page).to have_css('.test-comparison-bar-index-0-sex-woman')
        expect(page).to have_css('.test-comparison-bar-index-1-sex-woman')

        # Filter by sexuality
        sexuality_filter = all('.test-filter-sexuality', obscured: false).first
        sexuality_filter.click

        # Women should now not display
        expect(page).not_to have_css('.test-comparison-bar-index-0-sex-woman')
        expect(page).not_to have_css('.test-comparison-bar-index-1-sex-woman')

        # LGBQ+ should be there
        expect(page).to have_css('.test-comparison-bar-index-0-sexuality-lgbq')
        expect(page).to have_css('.test-comparison-bar-index-1-sexuality-lgbq')

        # Click All
        find('.test-filter-all', obscured: false).click

        # Expect to see Women again
        expect(page).to have_css('.test-comparison-bar-index-0-sex-woman')
        expect(page).to have_css('.test-comparison-bar-index-1-sex-woman')

        ## Test All
        click_on "All (#{assessment_2.created_at.year})"
        # LGBQ+ should now surface where it was neither top nor bottom 3 for
        # either year.
        within '.test-comparison-bar-index-0-sexuality-lgbq' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end
        within '.test-comparison-bar-index-1-sexuality-lgbq' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')
        end

        click_on "All (#{assessment_1.created_at.year})"
        # Should now see stuff that's just for 2020
        within '.test-comparison-bar-index-0-sex-man' do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end
        within '.test-comparison-bar-index-1-sex-man' do
          expect(page).to have_text 'No comparable data'
        end

        ## Phew, we made it!
      end
    end

    context 'if there is no old question' do
      before do
        question_2021.update!(old_question: nil)
        employee_answer_2021_alt_question.question.update!(old_question: nil)
      end

      it 'shows a message section & question level' do
        resize_to 1_920, 1200 do
          visit "/assessments/#{assessment_2.id}/survey_results/staff/comparisons"
          within "#test-section-number-#{question_2021.section.id}-0" do
            expect(page).to have_content('Comparison not available.')
            expect(page).to_not have_css('.test-colour-bar', visible: :hidden)
          end

          # Check that the expanded results match
          find("#expand-section-#{question_2021.section.number}-question-scores").click
          # Wait for it to load
          expect(page).to_not have_text 'Fetching results'
          within "#test-question-#{question_2021.id}-0" do
            expect(page).to have_content(assessment_1.created_at.year)
            expect(page).to have_content('Comparison not available.')
            expect(page).to_not have_css('.test-colour-bar', visible: :hidden)
          end
        end
      end
    end
  end
end
