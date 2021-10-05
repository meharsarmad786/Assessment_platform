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
    user.update!(name: 'Cat')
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
      expect(page).to have_content 'You cannot view the assessment results. No employees have responded yet.'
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
      expect(page).to have_content 'Your employee assessment is being processed.'
    end

    it 'the results page has the section and question titles', js: true do
      close_assessment!
      click_link 'View full employee results'
      find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
      find("#expand-section-#{employee_answer2.question.section.number}-question-scores").click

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
        expect(assessment.in_state?(:employee_assessment_launched)).to be true
      end

      it 'the user is redirected to the dashboard with an error message' do
        Sidekiq::Testing.inline! do
          click_link 'Close Assessment'
          expect(page).to have_content 'Oops, something went wrong. Please try again.'
        end
        expect(page).to have_content 'Close Assessment'
      end
    end

    context 'closing the assessment and then visiting the dashbaord' do
      before do
        close_assessment!
      end

      it 'the dashboard shows the employee results summary widget' do
        expect(page).to have_content 'Here are your employee results'
        expect(page).to have_content 'Your employee assessment results are ready to view.'
      end

      it 'the dashboard colour bars match the results page', js: true do
        def find_colour_ratios(preview = false)
          element_id = "##{"preview-" if preview}bar-section-#{employee_answer.question.section.id}"
          expect(page).to have_css("#{element_id} .test-colour-bar", visible: false)
          page.find(element_id).find('.test-colour-bar', visible: false).text
        end

        # Visit the Results page
        visit "/assessments/#{assessment.id}/employee_results"
        colour_ratios_on_results_page = find_colour_ratios

        # Visit the dashboard
        visit '/'
        colour_ratios_on_dashboard = find_colour_ratios(true)

        expect(colour_ratios_on_dashboard).to eq colour_ratios_on_results_page
      end
    end

    context 'with a recommended resource for a question' do
      let(:section_number) { employee_answer.question.section.number }

      before do
        close_assessment!
      end

      context 'if the organisation is a business' do
        # These live in our test Dato project.
        let(:resource_title) { 'TEST Dashboard - Business resource' }
        let(:resource_id) { '6402214' }
        let(:why_important) { 'This is some text to explain why this is important' }

        before do
          employee_answer.question.update(resource_one: resource_id)
          employee_answer.question.update(why_important: why_important)
          visit "/assessments/#{assessment.id}/employee_results"
        end

        it 'can view recommended resources for a question', js: true do
          expect(page).to have_content 'Your employees are finished'
          find("#expand-section-#{section_number}-question-scores").click
          find("#expand-#{employee_answer.question.id}").click
          expect(page).to have_content resource_title
        end

        it 'can view Why this is important text block', js: true do
          expect(page).to have_content 'Your employees are finished'
          find("#expand-section-#{section_number}-question-scores").click
          find("#expand-#{employee_answer.question.id}").click
          expect(page).to have_content why_important
        end
      end

      context 'if the organisation is a school', js: true do
        let(:resource_title) { 'TEST Dashboard - Education resource' }
        let(:resource_id) { '6402216' }
        let(:why_important) { 'This is some text to explain why this is important' }

        before do
          employee_answer.question.update(resource_one: resource_id)
          employee_answer.question.update(why_important: why_important)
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
          find("#expand-section-#{section_number}-question-scores").click
          find("#expand-#{employee_answer.question.id}").click
          expect(page).to have_content resource_title
        end

        it 'can view Why this is important text block' do
          find("#expand-section-#{section_number}-question-scores").click
          find("#expand-#{employee_answer.question.id}").click
          expect(page).to have_content why_important
        end
      end
    end

    context 'with a recommendations for a question' do
      let(:section_number) { employee_answer.question.section.number }
      let!(:recommendation_1) { create :recommendation, question: employee_answer.question, position: 1 }
      let!(:recommendation_2) { create :recommendation, question: employee_answer.question, position: 2 }
      let!(:recommendation_3) { create :recommendation, question: employee_answer.question, position: 3 }
      let!(:recommendation_4) { create :recommendation, question: employee_answer.question, position: 4 }

      before do
        close_assessment!
      end

      context 'if the organisation is a business' do
        context 'for a question without resources' do
          before do
            visit "/assessments/#{assessment.id}/employee_results"
            expect(page).to have_content 'Your employees are finished'
            find("#expand-section-#{section_number}-question-scores").click
            find("#expand-#{employee_answer.question.id}").click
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

        context 'for a question with resources' do
          # These live in our test Dato project.
          let(:resource_title) { 'TEST Dashboard - Business resource' }
          let(:resource_id) { '6402214' }

          before do
            employee_answer.question.update(resource_one: resource_id)
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'can only view the recommendations not the resources', js: true do
            expect(page).to have_content 'Your employees are finished'
            find("#expand-section-#{section_number}-question-scores").click
            find("#expand-#{employee_answer.question.id}").click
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

        context 'for a question without resources' do
          before do
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'can view the recommended for a question', js: true do
            expect(page).to have_content 'Your staff are finished'
            find("#expand-section-#{section_number}-question-scores").click
            find("#expand-#{employee_answer.question.id}").click
            expect(page).to have_content recommendation_1.title
            expect(page).to have_content recommendation_1.body.to_plain_text
          end
        end

        context 'for a question with resources' do
          # These live in our test Dato project.
          let(:resource_title) { 'TEST Dashboard - Business resource' }
          let(:resource_id) { '6402214' }

          before do
            employee_answer.question.update(resource_one: resource_id)
            visit "/assessments/#{assessment.id}/employee_results"
          end

          it 'can only view the recommendations not the resources', js: true do
            expect(page).to have_content 'Your staff are finished'
            find("#expand-section-#{section_number}-question-scores").click
            find("#expand-#{employee_answer.question.id}").click
            expect(page).to have_content recommendation_1.title
            expect(page).not_to have_content resource_title
          end
        end
      end
    end

    context 'for a child question', js: true, focus: true do
      context 'with no answers' do
        # Make a new question but don't answer it.
        let!(:question) do
          create :question, :likert, section: employee_answer.question.section, parent_question: employee_answer.question
        end
        let(:section_number) { question.section.number }

        it 'does not show the question', js: true do
          close_assessment!
          visit "/assessments/#{assessment.id}/employee_results"
          find("#expand-section-#{section_number}-question-scores").click
          # Wait for it to load
          expect(page).to have_text employee_answer.question.title
          expect(page).to_not have_text question.title
        end
      end

      context 'with some answers' do
        let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
        let(:section_number) { employee_answer.question.section.number }

        before do
          # Make a new answer for a new question
          @answer = create :answer, :likert
          @answer.submission.update!(assessment: assessment, submitted_at: Time.now)
          # Mark that question as a child of another question that already exists
          @answer.question.update!(
            parent_question: employee_answer.question,
            section: employee_answer.question.section
          )
          Rails.configuration.minimum_granularity = 1
        end

        after do
          Rails.configuration.minimum_granularity = original_minimum_granularity
        end

        context 'if there are not enough answers' do
          it 'does not show the question' do
            close_assessment!
            visit "/assessments/#{assessment.id}/employee_results"
            find("#expand-section-#{section_number}-question-scores").click
            # Wait for it to load
            expect(page).to have_text employee_answer.question.title
            expect(page).to_not have_text @answer.question.title
          end
        end

        context 'if there are enough answers' do
          before do
            @answer2 = create :answer, :likert, question: @answer.question
            @answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
          end

          it 'does show the question' do
            close_assessment!
            visit "/assessments/#{assessment.id}/employee_results"
            find("#expand-section-#{section_number}-question-scores").click
            # Wait for it to load
            expect(page).to have_text employee_answer.question.title
            expect(page).to have_text @answer.question.title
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
          find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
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
            find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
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
            find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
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

      it 'can filter away the results', js: true do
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

    context 'with default minmum granularity set to 0' do
      before do
        close_assessment!
        visit "/assessments/#{assessment.id}/employee_results"
      end

      # TODO: This is v. slow to repeat over and over for every filter. Refactor
      # as above so it's one test case for all filters.
      shared_examples 'filterable' do |field, value|
        it "can filter the results by #{field}", js: true do
          within "#bar-section-#{employee_answer4.question.section.id}" do
            # This text is what you expect when you have 1 strongly agree response
            # and 1 strongly disagree response.
            expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-50-50')
          end

          # Check that the expanded results match too
          find("#expand-section-#{employee_answer4.question.section.number}-question-scores").click
          # Wait for it to load
          expect(page).to_not have_text 'Fetching results'
          within "#test-question-#{employee_answer4.question.id}" do
            expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-50-50')
          end

          # Apply a filter.
          click_button 'Filter results'
          click_button field
          check value
          within('.modal') do
            click_button 'Filter results'
          end

          within "#bar-section-#{employee_answer4.question.section.id}" do
            # Having filtered away the strongly disagree response, the colour bar
            # shows only the strongly agree.
            expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '0-100-0-0')
          end

          # Check that the expanded results match too. This catches a regression
          # when we added turbo-frames to load these results and we weren't
          # passing through the filters. So the overview bar was fine but the
          # expanded data was not!
          find("#expand-section-#{employee_answer4.question.section.number}-question-scores").click
          # Wait for it to load
          expect(page).to_not have_text 'Fetching results'
          within "#test-question-#{employee_answer4.question.id}" do
            expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-0-0')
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
        within('.modal') do
          click_button 'Filter results'
        end

        expect(page).to have_text 'Filter Results'
        expect(page).to have_text 'No results matching those filters.'
      end
    end

    context 'if the minimum granularity is over 2', js: true do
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

      context 'with default minmum granularity set to 0' do
        before do
          close_assessment!
          click_link 'View full employee results'
        end

        # TODO: Again, as above, this is v. slow and should be combined into
        # one test that does all filters without the expensive set up every
        # time.
        shared_examples 'filterable' do |field, value|
          it "can filter the results by #{field}", js: true do
            within "#bar-section-#{employee_answer4.question.section.id}" do
              # This text is what you expect when you have 1 strongly agree response
              # and 1 strongly disagree response.
              expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-50-50')
            end

            # Apply a filter.
            click_button 'Filter results'
            click_button field
            check value
            within('.modal') do
              click_button 'Filter results'
            end

            within "#bar-section-#{employee_answer4.question.section.id}" do
              # Having filtered away the strongly disagree response, the colour bar
              # shows only the strongly disagree.
              expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-0-0')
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
        assessment.employee_survey.update!(demographics_version: 'v2')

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
        employee_answer3.submission.result.update!({
          socio_economic_status: :never_lower,
          pregnancy: :yes
        })
        employee_answer4.submission.result.update!({
          socio_economic_status: :currently_lower,
          pregnancy: :no
        })

        sign_in_and_otp user
        visit '/'
      end

      context 'with default minmum granularity set to 0' do
        before do
          close_assessment!
          click_link 'View full employee results'
        end

        it "Shouldn't show v1 filters or options", js: true do
          click_button 'Filter results'
          expect(page).to_not have_text('Belief in equal opportunities')
          click_button 'Gender'
          # Trans {man,woman} has moved into Sex
          expect(page).to_not have_text 'Trans man'
        end

        # TODO: Again, as above, this is v. slow and should be combined into
        # one test that does all filters without the expensive set up every
        # time.
        shared_examples 'filterable' do |field, value|
          it "can filter the results by #{field}", js: true do
            within "#bar-section-#{employee_answer4.question.section.id}" do
              # This text is what you expect when you have 1 strongly agree response
              # and 1 strongly disagree response.
              expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-50-50')
            end

            # Apply a filter.
            click_button 'Filter results'
            click_button field
            check value
            within('.modal') do
              click_button 'Filter results'
            end

            within "#bar-section-#{employee_answer4.question.section.id}" do
              # Having filtered away the strongly disagree response, the colour bar
              # shows only the strongly disagree.
              expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-0-0')
            end
          end
        end

        it_should_behave_like 'filterable', 'Pregnancy', 'Yes'
        it_should_behave_like 'filterable', 'Socio economic status', "I'm not currently (or previously) at a lower socio-economic status"
      end
    end
  end

  context 'with two dissimilar self assessment submissions' do
    let!(:answer3) { create(:answer, :progress, question: answer.question) }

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

  context 'with 7 employees of the same demographic' do
    let!(:employee_answer_1) { create(:answer, :likert) }
    let!(:employee_answer_2) { create(:answer, :likert) }
    let!(:employee_answer_3) { create(:answer, :likert) }
    let!(:employee_answer_4) { create(:answer, :likert) }
    let!(:employee_answer_5) { create(:answer, :likert) }
    let!(:employee_answer_6) { create(:answer, :likert) }
    let!(:employee_answer_7) { create(:answer, :likert) }
    let!(:happy_employee_answers) { [employee_answer_1, employee_answer_2, employee_answer_3] }
    let!(:sad_employee_answers) { [employee_answer_4, employee_answer_5, employee_answer_6, employee_answer_7] }
    let!(:question) { employee_answer_1.question }

    before do
      assessment.employee_survey = question.section.survey
      # It's a V2 survey
      assessment.employee_survey.update! demographics_version: 'v2'
      # Pair the self assessment answers with the employee answers.
      # (Representative questions have corresponding employee assessment questions)
      question.update!(number: answer.question.number)
      question.section.update!(number: answer.question.section.number)

      happy_employee_answers.each do |answer|
        # Set the answer values
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer.submission.update!(
          assessment: assessment,
          location_id: location1.id,
          department_id: department1.id,
          submitted_at: Time.now
        )

        # Join all the answers up to the same question
        answer.update!(question: question)

        # Set the employee demographics
        # (These are v2 demographics)
        answer.submission.result.update!({
          sex: :woman,
          gender: :matches_assignment_at_birth,
          ethnic_group: :asian_or_asian_british,
          sexuality: :heterosexual,
          religion: :christian,
          parental_status: :parent,
          disability: :no,
          age: :'30_39',
          socio_economic_status: :never_lower
        })
      end

      sad_employee_answers.each do |answer|
        # Set the answer values
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer.submission.update!(
          assessment: assessment,
          location_id: location1.id,
          department_id: department1.id,
          submitted_at: Time.now
        )

        # Join all the answers up to the same question
        answer.update!(question: question)

        # Set the employee demographics
        # (as above, are v2)
        answer.submission.result.update!({
          sex: :man,
          gender: :matches_assignment_at_birth,
          ethnic_group: :asian_or_asian_british,
          sexuality: :heterosexual,
          religion: :christian,
          parental_status: :parent,
          disability: :no,
          age: :'30_39',
          socio_economic_status: :never_lower
        })
      end
      sign_in_and_otp user
      visit '/'
      close_assessment!
      click_link 'View full employee results'
    end

    it 'should display top 3 and bottom 3 demographics for a question', js: true do
      find("#expand-section-#{question.section.number}-question-scores").click
      find("#expand-#{question.id}").click

      expect(page).to have_text('Demographic breakdown')
      expect(page).to have_text('Groups who responded most negatively:')
      expect(page).to have_text('Groups who responded most positively:')
      # I've also picked a group, here, to try and cover that too.
      expect(page).to have_css('.test-top-3-label', text: 'Parents and carers')
      expect(page).to have_css('.test-top-3-label', text: 'Women')

      expect(page).to have_css('.test-bottom-3-label', text: 'Men')
    end

    it 'should display all demographics for a question', js: true do
      find("#expand-section-#{question.section.number}-question-scores").click
      find("#expand-#{question.id}").click

      expect(page).to have_text('All demographics')
      find('.test-all-demographics-tab-link').click

      expect(page).to have_css('.test-all-demographics-label', text: 'Parents and carers')
    end
  end
end
