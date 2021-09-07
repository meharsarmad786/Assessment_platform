require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature do
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  let!(:answer) { create(:answer, :progress) }
  let!(:answer2) { create(:answer, :progress) }
  # The assessment we'll be tying stuff to
  let(:assessment) { answer.submission.assessment }
  # We'll move the assessment so it's owned by this org
  let(:organisation) { create(:organisation, :complete_with_info) }
  let(:user) { organisation.owner }

  # Add some locations for filtering later.
  let!(:location1) { create(:location, name: 'London', assessment: assessment) }
  let!(:location2) { create(:location, assessment: assessment) }
  # And departments
  let!(:department1) { create(:department, name: 'Sales', assessment: assessment) }
  let!(:department2) { create(:department, assessment: assessment) }

  before do
    # Tie the assessment to the right surveys
    assessment.representative_survey = answer.question.section.survey
    answer.submission.result.update!(user: user)
    # The user has the name 'Cat'
    user.update!(name: "Cat")
    # Set answer2's submission answer's sumbission
    answer2.update!(submission_id: answer.submission.id)
    # The user must be the organisation owner for that assessment.
    assessment.update!(organisation: organisation)
    # The assessment is in the employee assessment state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update!(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
  end

  context 'before the employees have submitted their responses' do
    before do
      sign_in_and_otp user
      visit '/'
    end

    it 'trying to view the results redirects with a nice flash message' do
      visit "/assessments/#{assessment.id}/employee_results"
      expect(page).to have_content "You cannot view the assessment results. No employees have responded yet."
      expect(page).to have_content 'You have launched your employee assessments'
    end
  end

  context 'if the employees have submitted their responses' do
    let(:employee_answer) { create(:answer, :likert) }
    let(:employee_answer2) { create(:answer, :likert) }
    let(:employee_survey) { employee_answer.question.section.survey }

    before do
      # Pair the self assessment answers with the employee answers.
      # (Representative questions have corresponding employee assessment questions)
      employee_answer.question.update!(number: answer.question.number)
      employee_answer.question.section.update!(number: answer.question.section.number)
      employee_answer2.question.update!(number: answer2.question.number)
      employee_answer2.question.section.update!(number: answer2.question.section.number)
      # The employees have submitted their responses
      employee_answer.submission.update!(assessment: assessment, submitted_at: Time.now)
      employee_answer2.submission.update!(assessment: assessment, submitted_at: Time.now)

      # Make sure the questions are in the same survey
      employee_answer2.question.section.update(survey: employee_survey)

      # Tie the assessment up to the right survey
      assessment.employee_survey = employee_answer.question.section.survey

      sign_in_and_otp user
      visit '/'
    end

    it 'shows the Close assessment widget' do
      expect(page).to have_content 'Close Assessment'
    end

    it 'closing the assessment displays the "Assessment Processing" widget' do
      click_link 'Close Assessment'
      expect(page).to have_content "Your employee assessment is being processed."
    end

    it 'the results page has the section and question titles', js: true do
      close_assessment!
      click_link 'View full employee results'
      click_button "Expand section #{employee_answer.question.section.number} question scores"
      click_button "Expand section #{employee_answer2.question.section.number} question scores"

      # Give the page more height; the second section might be off screen
      page.current_window.resize_to 1_920, 1200

      expect(page).to have_content employee_answer.question.title
      expect(page).to have_content employee_answer.question.section.title
      expect(page).to have_content employee_answer2.question.title
      expect(page).to have_content employee_answer2.question.section.title
    end

    context 'if something goes wrong when closing the assessment' do
      before do
        allow_any_instance_of(Assessment)
          .to receive(:transition_to!)
          .with(:employee_assessment_closed)
          .and_raise(Statesman::TransitionFailedError)
      end

      it 'the assessment is not transitioned' do
        expect(assessment.in_state? :employee_assessment_launched).to be true
      end

      it 'the user is redirected to the dashboard with an error message' do
        Sidekiq::Testing.inline! do
          click_link 'Close Assessment'
          expect(page).to have_content "Oops, something went wrong. Please try again."
        end
        expect(page).to have_content 'Close Assessment'
      end
    end

    context "closing the assessment and then visiting the dashbaord" do
      before do
        close_assessment!
      end

      it 'the dashboard shows the employee results summary widget' do
        expect(page).to have_content "Here are your employee results"
        expect(page).to have_content "Your employee assessment results are ready to view."
      end

      it 'the dashboard colour bars match the results page'do
        def find_colour_ratios
          element_id = "#test-section-number-#{employee_answer.question.section.id}"
          return page.find(element_id).find(".test-colour-bar").text
        end

        # Visit the Results page
        visit "/assessments/#{assessment.id}/employee_results"
        colour_ratios_on_results_page = find_colour_ratios

        # Visit the dashboard
        visit '/'
        colour_ratios_on_dashboard = find_colour_ratios

        expect(colour_ratios_on_dashboard).to eq colour_ratios_on_results_page
      end
    end

    context 'with a recommended resource for a question' do
      let(:section_number) { employee_answer.question.section.number }
      let(:question_number) { employee_answer.question.number }

      before do
        close_assessment!
      end

      context 'if the organisation is a business' do
        # These live in our test Dato project.
        let(:resource_title) { 'TEST Dashboard - Business resource' }
        let(:resource_id) { '6402214' }

        before do
          employee_answer.question.update(resource_one: resource_id)
          visit "/assessments/#{assessment.id}/employee_results"
        end

        it 'can view recommended resources for a question', js: true do
          expect(page).to have_content "Your employees are finished"
          click_on "Expand section #{section_number} question scores"
          click_on "Expand question #{section_number}.#{question_number} score"
          expect(page).to have_content resource_title
        end
      end

      context 'if the organisation is a school', js: true do
        let(:resource_title) { 'TEST Dashboard - Education resource' }
        let(:resource_id) { '6402216' }

        before do
          employee_answer.question.update(resource_one: resource_id)
          employee_answer.question.section.survey.update(organisation_type: :school)
          employee_answer.submission.assessment.organisation.update(
            organisation_type: :school,
            urn: '1234',
            educational_setting_type: EducationalSettingType.names.sample,
            website: FFaker::Internet.http_url,
            cluster_chain_or_mat: 'no',
            student_body_makeup: :mixed_sex
          )

          employee_answer.question.update(resource_one: resource_id)
          visit "/assessments/#{assessment.id}/employee_results"
        end

        it 'can view recommended resources for a question' do
          click_on "Expand section #{section_number} question scores"
          click_on "Expand question #{section_number}.#{question_number} score"
          expect(page).to have_content resource_title
        end
      end
    end

    context 'with a recommendations for a question' do
      let(:section_number) { employee_answer.question.section.number }
      let(:question_number) { employee_answer.question.number }
      let!(:recommendation_1) { create :recommendation, question: employee_answer.question }
      let!(:recommendation_2) { create :recommendation, question: employee_answer.question }
      let!(:recommendation_3) { create :recommendation, question: employee_answer.question }
      let!(:recommendation_4) { create :recommendation, question: employee_answer.question }

      before do
        close_assessment!
      end

      context 'if the organisation is a business' do
        context "for a question without resources" do
          before do
            visit "/assessments/#{assessment.id}/employee_results"
            expect(page).to have_content "Your employees are finished"
            click_on "Expand section #{section_number} question scores"
            click_on "Expand question #{section_number}.#{question_number} score"
          end

          it 'can view the recommended for a question', js: true do
            expect(page).to have_content recommendation_1.title
            expect(page).to have_content recommendation_1.body.to_plain_text
          end

          it 'only displays the top three recommendations', js: true do
            expect(page).to have_content recommendation_1.title
            expect(page).to have_content recommendation_2.title
            expect(page).to have_content recommendation_3.title
            expect(page).not_to have_content recommendation_4.title
          end

          it 'displays the recommendations in postion order', js: true do
            expect(page) =~ /#{recommendation_1.title}.*#{recommendation_2.title}.*#{recommendation_4.title}/
          end
        end

        context "for a question with resources" do
          # These live in our test Dato project.
          let(:resource_title) { 'TEST Dashboard - Business resource' }
          let(:resource_id) { '6402214' }

          before do
            employee_answer.question.update(resource_one: resource_id)
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'can only view the recommendations not the resources', js: true do
            expect(page).to have_content "Your employees are finished"
            click_on "Expand section #{section_number} question scores"
            click_on "Expand question #{section_number}.#{question_number} score"
            expect(page).to have_content recommendation_1.title
            expect(page).not_to have_content resource_title
          end
        end
      end

      context 'if the organisation is a school', js: true do
        before do
          employee_answer.question.section.survey.update(organisation_type: :school)
          employee_answer.submission.assessment.organisation.update(
            organisation_type: :school,
            urn: '1234',
            educational_setting_type: EducationalSettingType.names.sample,
            website: FFaker::Internet.http_url,
            cluster_chain_or_mat: 'no',
            student_body_makeup: :mixed_sex
          )
        end

        context "for a question without resources" do
          before do
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'can view the recommended for a question', js: true do
            expect(page).to have_content "Your employees are finished"
            click_on "Expand section #{section_number} question scores"
            click_on "Expand question #{section_number}.#{question_number} score"
            expect(page).to have_content recommendation_1.title
            expect(page).to have_content recommendation_1.body.to_plain_text
          end
        end

        context "for a question with resources" do
          # These live in our test Dato project.
          let(:resource_title) { 'TEST Dashboard - Business resource' }
          let(:resource_id) { '6402214' }

          before do
            employee_answer.question.update(resource_one: resource_id)
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'can only view the recommendations not the resources', js: true do
            expect(page).to have_content "Your employees are finished"
            click_on "Expand section #{section_number} question scores"
            click_on "Expand question #{section_number}.#{question_number} score"
            expect(page).to have_content recommendation_1.title
            expect(page).not_to have_content resource_title
          end
        end
      end
      end

    context 'for an important question' do
      before do
        employee_answer.question.update! important: true
      end

      context 'if we have a minimum threshold hiding demographic results, but overall score was bad' do
        let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
        before do
          employee_answer.answer_value.update! chosen_option: 0
          employee_answer2.answer_value.update! chosen_option: 0

          Rails.configuration.minimum_granularity = 6
          close_assessment!
          visit "/assessments/#{assessment.id}/employee_results"
        end

        after do
          Rails.configuration.minimum_granularity = original_minimum_granularity
        end

        it 'shows a flag', js: true do
          within '.test-flag' do
            expect(page).to have_css('svg')
            expect(page).to have_text(1)
          end
          # Expand the section
          click_on "Expand section #{employee_answer.question.section.number} question scores"
          # Check for the flag & tooltip
          within "#test-question-#{employee_answer.question.id}" do
            expect(page).to_not have_text(I18n.t('assessments.employee_results.flag.tooltip'))
            find("[data-target='tooltip.trigger']").click
            expect(page).to have_text(I18n.t('assessments.employee_results.flag.tooltip'))
          end
        end
      end

      context 'if the answer was bad' do
        context 'for a reverse_score: false question' do
          before do
            employee_answer.answer_value.update!(chosen_option: 0)
            close_assessment!
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'shows a flag for the section, with a number' do
            within '.test-flag' do
              expect(page).to have_css('svg')
              expect(page).to have_text(1)
            end
          end

          it 'shows a flag next to the question, which shows a tooltip', js: true do
            # Expand the section
            click_on "Expand section #{employee_answer.question.section.number} question scores"
            # Check for the flag & tooltip
            within "#test-question-#{employee_answer.question.id}" do
              expect(page).to_not have_text(I18n.t('assessments.employee_results.flag.tooltip'))
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(I18n.t('assessments.employee_results.flag.tooltip'))
            end
          end
        end

        context 'for a reverse_score: true question' do
          before do
            employee_answer.question.update reverse_score: true
            employee_answer.answer_value.update!(chosen_option: 4)
            close_assessment!
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'shows a flag for the section, with a number' do
            within '.test-flag' do
              expect(page).to have_css('svg')
              expect(page).to have_text(1)
            end
          end

          it 'shows a flag next to the question, which shows a tooltip', js: true do
            # Expand the section
            click_on "Expand section #{employee_answer.question.section.number} question scores"
            # Check for the flag & tooltip
            within "#test-question-#{employee_answer.question.id}" do
              expect(page).to_not have_text(I18n.t('assessments.employee_results.flag.tooltip'))
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(I18n.t('assessments.employee_results.flag.tooltip'))
            end
          end
        end
      end

      context 'if the answer was good' do
        context 'for a reverse_score: false question' do
          before do
            employee_answer.answer_value.update!(chosen_option: 4)
            close_assessment!
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'does not show a flag' do
            expect(page).to_not have_css('.test-flag')
          end
        end

        context 'for a reverse_score: true question' do
          before do
            employee_answer.question.update reverse_score: true
            employee_answer.answer_value.update!(chosen_option: 0)
            close_assessment!
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'does not show a flag' do
            expect(page).to_not have_css('.test-flag')
          end
        end
      end
    end

    context 'with two similar employees' do
      before do
        demographic_data = {
          gender: :woman,
          sex: :woman,
          ethnic_group: :white_british,
          sexuality: :heterosexual,
          religion: :christian,
          parental_status: :parent,
          disability: :no,
          belief_in_equal_opportunities: :yes
        }
        employee_answer.submission.result.update(demographic_data)
        employee_answer2.submission.result.update(demographic_data)
        close_assessment!
        visit "/assessments/#{assessment.id}/employee_results"
      end

      it "can filter away the results", js: true do
        [['Gender', 'Man'],
         ['Sex', 'Male'],
         ['Ethnic group', 'Chinese'],
         ['Sexuality', 'LGBQ+'],
         ['Religion', 'Muslim'],
         ['Parental status', 'Carer'],
         ['Disability', 'Yes'],
         ['Belief in equal opportunities', 'No']].each do |pair|
           field = pair[0]
           value = pair[1]

           expect(page).to have_content 'Filter Results'
           expect(page).to_not have_link 'Clear filters'
           expect(page).to_not have_content 'No results matching those filters.'

           # Apply a filter.
           click_button 'Filter results'
           click_button field
           check value
           within('.modal') do
             click_button 'Filter results'
           end

           expect(page).to have_link 'Clear filters'
           expect(page).to have_content 'No results matching those filters.'
           click_link 'Clear filters'
        end
      end
    end
  end

  context 'with two dissimilar employees' do
    let!(:employee_answer3) { create(:answer, :likert) }
    let!(:employee_answer4) { create(:answer, :likert, question: employee_answer3.question) }

    before do
      assessment.employee_survey = employee_answer3.question.section.survey

      # Pair the self assessment answers with the employee answers.
      # (Representative questions have corresponding employee assessment questions)
      employee_answer3.question.update!(number: answer.question.number)
      employee_answer3.question.section.update!(number: answer.question.section.number)
      employee_answer4.question.update!(number: answer2.question.number)
      employee_answer4.question.section.update!(number: answer2.question.section.number)

      # Set the answer values
      employee_answer3.answer_value.update!(chosen_option: :strongly_agree)
      employee_answer4.answer_value.update!(chosen_option: :strongly_disagree)
      employee_answer3.submission.update!(
        assessment: assessment,
        location_id: location1.id,
        department_id: department1.id,
        submitted_at: Time.now
      )
      employee_answer4.submission.update!(
        assessment: assessment,
        location_id: location2.id,
        department_id: department2.id,
        submitted_at: Time.now
      )
      # Set the employee genders
      employee_answer3.submission.result.update!({
        gender: :woman,
        sex: :woman,
        ethnic_group: :asian_chinese,
        sexuality: :lgbq,
        religion: :muslim,
        parental_status: :carer,
        disability: :yes,
        belief_in_equal_opportunities: :no
      })
      employee_answer4.submission.result.update!({
        gender: :man,
        sex: :man,
        ethnic_group: :white_british,
        sexuality: :heterosexual,
        religion: :christian,
        parental_status: :parent,
        disability: :no,
        belief_in_equal_opportunities: :yes
      })

      sign_in_and_otp user
      visit '/'
    end

    context "with default minmum granularity set to 0" do
      before do
        close_assessment!
        visit "/assessments/#{assessment.id}/employee_results"
      end

      # TODO: This is v. slow to repeat over and over for every filter. Refactor
      # as above so it's one test case for all filters.
      shared_examples 'filterable' do |field, value|
        it "can filter the results by #{field}", js: true do
          within "#test-section-number-#{employee_answer4.question.section.id}" do
            # This text is what you expect when you have 1 strongly agree response
            # and 1 strongly disagree response.
            expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-50-50")
          end

          # Check that the expanded results match too
          click_button "Expand section #{employee_answer4.question.section.number} question scores"
          # Wait for it to load
          expect(page).to_not have_text "Fetching results"
          within "#test-question-#{employee_answer4.question.id}" do
            expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-50-50")
          end

          # Apply a filter.
          click_button 'Filter results'
          click_button field
          check value
          within ('.modal') do
            click_button 'Filter results'
          end

          within "#test-section-number-#{employee_answer4.question.section.id}" do
            # Having filtered away the strongly disagree response, the colour bar
            # shows only the strongly agree.
            expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "0-100-0-0")
          end

          # Check that the expanded results match too. This catches a regression
          # when we added turbo-frames to load these results and we weren't
          # passing through the filters. So the overview bar was fine but the
          # expanded data was not!
          click_button "Expand section #{employee_answer4.question.section.number} question scores"
          # Wait for it to load
          expect(page).to_not have_text "Fetching results"
          within "#test-question-#{employee_answer4.question.id}" do
            expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-0-0")
          end
        end
      end

      it_should_behave_like 'filterable', 'Location', 'London'
      it_should_behave_like 'filterable', 'Department', 'Sales'
      it_should_behave_like 'filterable', 'Gender', 'Woman'
      it_should_behave_like 'filterable', 'Sex', 'Female'
      it_should_behave_like 'filterable', 'Ethnic group', 'Chinese'
      it_should_behave_like 'filterable', 'Sexuality', 'LGBQ+'
      it_should_behave_like 'filterable', 'Religion', 'Muslim'
      it_should_behave_like 'filterable', 'Parental status', 'Carer'
      it_should_behave_like 'filterable', 'Disability', 'Yes'
      it_should_behave_like 'filterable', 'Belief in equal opportunities', 'No'
    end

    context 'if the minimum granularity is 2', js: true do
      let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
      before do
        Rails.configuration.minimum_granularity = 2
        close_assessment!
        visit "/assessments/#{assessment.id}/employee_results"
      end

      after do
        Rails.configuration.minimum_granularity = original_minimum_granularity
      end

      it 'returns empty results after filtering, because you are filtering too fine-grained' do
        # Apply a filter.
        click_button 'Filter results'
        click_button 'Gender'
        check 'Woman'
        within ('.modal') do
          click_button 'Filter results'
        end

        expect(page).to have_text 'Filter Results'
        expect(page).to have_text 'No results matching those filters.'
      end
    end

    context "if the minimum granularity is over 2", js: true do
      let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

      before do
        Rails.configuration.minimum_granularity = 3
        close_assessment!
        visit "/assessments/#{assessment.id}/employee_results"
      end

      after do
        Rails.configuration.minimum_granularity = original_minimum_granularity
      end

      it "doesn't allow you to filter" do
        expect(page).to_not have_text 'Filter results'
        # But still shows you the results; we had a regression
        # where we also stopped showing the results, oops.
        expect(page).to have_text employee_answer3.question.section.title
      end
    end
  end

  context 'with a reverse_score likert question' do
    context 'with two dissimilar employees' do
      let!(:employee_answer3) { create(:answer, :reverse_likert) }
      let!(:employee_answer4) { create(:answer, :reverse_likert, question: employee_answer3.question) }
      before do
        assessment.employee_survey = employee_answer3.question.section.survey

        # Pair the self assessment answers with the employee answers.
        # (Representative questions have corresponding employee assessment questions)
        employee_answer3.question.update!(number: answer.question.number)
        employee_answer3.question.section.update!(number: answer.question.section.number)
        employee_answer4.question.update!(number: answer2.question.number)
        employee_answer4.question.section.update!(number: answer2.question.section.number)
        # Set the answer values
        employee_answer3.answer_value.update!(chosen_option: :strongly_disagree)
        employee_answer4.answer_value.update!(chosen_option: :strongly_agree)
        employee_answer3.submission.update!(
          assessment: assessment,
          location_id: location1.id,
          department_id: department1.id,
          submitted_at: Time.now
        )
        employee_answer4.submission.update!(
          assessment: assessment,
          location_id: location2.id,
          department_id: department2.id,
          submitted_at: Time.now
        )
        # Set the employee genders
        employee_answer3.submission.result.update!({
          gender: :woman,
          sex: :woman,
          ethnic_group: :asian_chinese,
          sexuality: :lgbq,
          religion: :muslim,
          parental_status: :carer,
          disability: :yes,
          belief_in_equal_opportunities: :no
        })
        employee_answer4.submission.result.update!({
          gender: :man,
          sex: :man,
          ethnic_group: :white_british,
          sexuality: :heterosexual,
          religion: :christian,
          parental_status: :parent,
          disability: :no,
          belief_in_equal_opportunities: :yes
        })

        sign_in_and_otp user
        visit '/'
      end

      context "with default minmum granularity set to 0" do
        before do
          close_assessment!
          click_link 'View full employee results'
        end

        # TODO: Again, as above, this is v. slow and should be combined into
        # one test that does all filters without the expensive set up every
        # time.
        shared_examples 'filterable' do |field, value|
          it "can filter the results by #{field}", js: true do
            within "#test-section-number-#{employee_answer4.question.section.id}" do
              # This text is what you expect when you have 1 strongly agree response
              # and 1 strongly disagree response.
              expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-50-50")
            end

            # Apply a filter.
            click_button 'Filter results'
            click_button field
            check value
            within ('.modal') do
              click_button 'Filter results'
            end

            within "#test-section-number-#{employee_answer4.question.section.id}" do
              # Having filtered away the strongly disagree response, the colour bar
              # shows only the strongly disagree.
              expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-0-0")
            end
          end
        end

        it_should_behave_like 'filterable', 'Location', 'London'
        it_should_behave_like 'filterable', 'Department', 'Sales'
        it_should_behave_like 'filterable', 'Gender', 'Woman'
        it_should_behave_like 'filterable', 'Sex', 'Female'
        it_should_behave_like 'filterable', 'Ethnic group', 'Chinese'
        it_should_behave_like 'filterable', 'Sexuality', 'LGBQ+'
        it_should_behave_like 'filterable', 'Religion', 'Muslim'
        it_should_behave_like 'filterable', 'Parental status', 'Carer'
        it_should_behave_like 'filterable', 'Disability', 'Yes'
        it_should_behave_like 'filterable', 'Belief in equal opportunities', 'No'
      end
    end

    context 'V2 survey with two dissimilar employees' do
      let!(:employee_answer3) { create(:answer, :reverse_likert) }
      let!(:employee_answer4) { create(:answer, :reverse_likert, question: employee_answer3.question) }
      before do
        assessment.employee_survey = employee_answer3.question.section.survey
        assessment.employee_survey.update!(demographics_version: "v2")

        # Pair the self assessment answers with the employee answers.
        # (Representative questions have corresponding employee assessment questions)
        employee_answer3.question.update!(number: answer.question.number)
        employee_answer3.question.section.update!(number: answer.question.section.number)
        employee_answer4.question.update!(number: answer2.question.number)
        employee_answer4.question.section.update!(number: answer2.question.section.number)
        # Set the answer values
        employee_answer3.answer_value.update!(chosen_option: :strongly_disagree)
        employee_answer4.answer_value.update!(chosen_option: :strongly_agree)
        employee_answer3.submission.update!(
          assessment: assessment,
          location_id: location1.id,
          department_id: department1.id,
          submitted_at: Time.now
        )
        employee_answer4.submission.update!(
          assessment: assessment,
          location_id: location2.id,
          department_id: department2.id,
          submitted_at: Time.now
        )
        # Set the employee genders
        employee_answer3.submission.result.update!({
          socio_economic_status: :never_lower,
          additional_needs: :yes,
          pregnancy: :yes
        })
        employee_answer4.submission.result.update!({
          socio_economic_status: :currently_lower,
          additional_needs: :no,
          pregnancy: :no
        })

        sign_in_and_otp user
        visit '/'
      end

      context "with default minmum granularity set to 0" do
        before do
          close_assessment!
          click_link 'View full employee results'
        end

        it "Shouldn't show v1 filters or options", js: true do
          click_button "Filter results"
          expect(page).to_not have_text("Belief in equal opportunities")
          click_button "Gender"
          # Trans {man,woman} has moved into Sex
          expect(page).to_not have_text "Trans man"
        end

        # TODO: Again, as above, this is v. slow and should be combined into
        # one test that does all filters without the expensive set up every
        # time.
        shared_examples 'filterable' do |field, value|
          it "can filter the results by #{field}", js: true do
            within "#test-section-number-#{employee_answer4.question.section.id}" do
              # This text is what you expect when you have 1 strongly agree response
              # and 1 strongly disagree response.
              expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-50-50")
            end

            # Apply a filter.
            click_button 'Filter results'
            click_button field
            check value
            within ('.modal') do
              click_button 'Filter results'
            end

            within "#test-section-number-#{employee_answer4.question.section.id}" do
              # Having filtered away the strongly disagree response, the colour bar
              # shows only the strongly disagree.
              expect(page).to have_css(".test-colour-bar", visible: :hidden, text: "100-0-0")
            end
          end
        end

        it_should_behave_like "filterable", "Pregnancy", "Yes"
        it_should_behave_like "filterable", "Socio economic status", "I'm not currently (or previously) at a lower socio-economic status"
        it_should_behave_like "filterable", "Additional needs", "Yes"
      end
    end
  end

  context 'with two dissimilar self assessment submissions' do
    let!(:answer3) { create(:answer, :progress, question: answer.question)  }

    before do
      answer3.question.update!(section_id: answer.question.section.id)
      answer.submission.update!(
        assessment: assessment,
        location_id: location1.id,
        department_id: department1.id,
        submitted_at: Time.now
      )
      answer3.submission.update!(
        assessment: assessment,
        location_id: location2.id,
        department_id: department2.id,
        submitted_at: Time.now
      )
    end

    context 'and two dissimilar employees' do
      let!(:employee_answer3) { create(:answer, :likert) }

      before do
        assessment.employee_survey = employee_answer3.question.section.survey

        # Pair the self assessment answers with the employee answers.
        # (Representative questions have corresponding employee assessment questions)
        employee_answer3.question.update!(number: answer.question.number)
        employee_answer3.question.section.update!(number: answer.question.section.number)

        # Set the answer values
        employee_answer3.answer_value.update!(chosen_option: :strongly_agree)
        employee_answer3.submission.update!(
          assessment: assessment,
          location_id: location1.id,
          submitted_at: Time.now
        )

        sign_in_and_otp user
        visit '/'
        close_assessment!
      end
    end
  end

  context "for an org with two assessments", js: true do
    context "close the first assessment" do
      let(:year_old_section_title) { "Section from a year ago" }
      let(:current_section_title) { "Section from this year" }
      let(:employee_answer) { create(:answer, :likert) }
      let(:employee_answer2) { create(:answer, :likert) }
      let(:employee_survey) { employee_answer.question.section.survey }

      before do
        # Pair the self assessment answers with the employee answers.
        # (Representative questions have corresponding employee assessment questions)
        employee_answer.question.update!(number: answer.question.number)
        employee_answer.question.section.update!(number: answer.question.section.number)
        employee_answer2.question.update!(number: answer2.question.number)
        employee_answer2.question.section.update!(number: answer2.question.section.number)
        # The employees have submitted their responses
        employee_answer.submission.update!(assessment: assessment, submitted_at: Time.now)
        employee_answer2.submission.update!(assessment: assessment, submitted_at: Time.now)

        # Make sure the questions are in the same survey
        employee_answer2.question.section.update(survey: employee_survey)

        # Tie the assessment up to the right survey
        assessment.employee_survey = employee_answer.question.section.survey
        employee_answer.question.section.update!(title: year_old_section_title)
        assessment.update(created_at: 1.year.ago)

        sign_in_and_otp user
        visit '/'
        close_assessment!
      end

      context "close the second assessment" do
        # Create answera to a self-assessment so we can progress the assessment
        # through all the stages.
        let!(:answer_3) { create(:answer, :progress) }
        let!(:answer_4) { create(:answer, :progress) }
        # The assessment we'll be tying stuff to
        let!(:assessment_2) { answer_3.submission.assessment }
        let(:employee_answer_3) { create(:answer, :likert) }
        let(:employee_answer_4) { create(:answer, :likert) }
        let(:employee_survey_2) { employee_answer.question.section.survey }

        before do
          # Tie the assessment to the right surveys
          assessment_2.representative_survey = answer_3.question.section.survey
          answer_3.submission.result.update!(user: user)
          # Set answer_3's submission answer_4's sumbission
          answer_4.update!(submission_id: answer_3.submission.id)
          # The user must be the organisation owner for that assessment.
          assessment_2.update!(organisation: organisation)
          # The assessment is in the employee assessment state
          assessment_2.transition_to! :setting_up
          assessment_2.transition_to! :self_assessment_launched
          answer_3.submission.update!(submitted_at: Time.now)
          assessment_2.transition_to! :self_assessment_closed
          assessment_2.transition_to! :employee_assessment_launched

          # Pair the self assessment answers with the employee answers.
          # (Representative questions have corresponding employee assessment questions)
          employee_answer_3.question.update!(number: answer_3.question.number)
          employee_answer_3.question.section.update!(number: answer_4.question.section.number)
          employee_answer_4.question.update!(number: answer2.question.number)
          employee_answer_4.question.section.update!(number: answer_4.question.section.number)
          # The employees have submitted their responses
          employee_answer_3.submission.update!(assessment: assessment_2, submitted_at: Time.now)
          employee_answer_4.submission.update!(assessment: assessment_2, submitted_at: Time.now)

          # Make sure the questions are in the same survey
          employee_answer_4.question.section.update(survey: employee_survey)

          # Tie the assessment up to the right survey
          assessment_2.employee_survey = employee_answer_3.question.section.survey
          employee_answer_3.question.section.update!(title: current_section_title)

          visit '/'
          close_assessment!
          visit "/assessments/#{assessment_2.id}/employee_results"
        end

        it "can toggle between previous results" do
          click_button assessment_2.created_at.year.to_s
          click_link assessment.created_at.year.to_s
          expect(current_path).to eq "/assessments/#{assessment.id}/employee_results"
          click_button assessment.created_at.year.to_s
          click_link assessment_2.created_at.year.to_s
          expect(current_path).to eq "/assessments/#{assessment_2.id}/employee_results"
        end

        it "can toggle between previous results" do
          expect(page).to have_content current_section_title
          click_button assessment_2.created_at.year.to_s
          click_link assessment.created_at.year.to_s
          expect(page).to have_content year_old_section_title
          click_button assessment.created_at.year.to_s
          click_link assessment_2.created_at.year.to_s
          expect(page).to have_content current_section_title
        end
      end
    end
  end
end
