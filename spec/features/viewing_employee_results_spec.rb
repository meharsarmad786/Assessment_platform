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
      resize_to 1_920, 1_200 do
        expect(page).to have_content employee_answer.question.title
        expect(page).to have_content employee_answer.question.section.title
        expect(page).to have_content employee_answer2.question.title
        expect(page).to have_content employee_answer2.question.section.title
      end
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

    context 'closing the assessment and then visiting the dashboard' do
      before do
        close_assessment!
      end

      it 'the dashboard shows the employee results summary widget' do
        expect(page).to have_content 'Here are your Employee results'
        expect(page).to have_content 'Your Employee Assessment results are ready to view.'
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
          el = find("#expand-#{employee_answer.question.id}")
          page.scroll_to(el, :center)
          el.click
          expect(page).to have_content resource_title
        end

        it 'can view Why this is important text block', js: true do
          resize_to 1920, 1200 do
            expect(page).to have_content 'Your employees are finished'
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content why_important
          end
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
          resize_to 1920, 1200 do
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content resource_title
          end
        end

        it 'can view Why this is important text block' do
          resize_to 1920, 1200 do
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content why_important
          end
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
            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click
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

            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click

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
            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click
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
            el = find("#expand-#{employee_answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content recommendation_1.title
            expect(page).not_to have_content resource_title
          end
        end
      end
    end

    context 'for a child question', js: true do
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
            expect(page).to_not have_text(I18n.t('assessments.employee_results.flag.important_tooltip'))
            find("[data-target='tooltip.trigger']").click
            expect(page).to have_text(I18n.t('assessments.employee_results.flag.important_tooltip'))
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
              expect(page).to_not have_text(I18n.t('assessments.employee_results.flag.important_tooltip'))
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(I18n.t('assessments.employee_results.flag.important_tooltip'))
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
              expect(page).to_not have_text(I18n.t('assessments.employee_results.flag.important_tooltip'))
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(I18n.t('assessments.employee_results.flag.important_tooltip'))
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
        submitted_at: Time.now
      )
      employee_answer4.submission.update!(
        assessment: assessment,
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
          submitted_at: Time.now
        )
        employee_answer4.submission.update!(
          assessment: assessment,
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
          submitted_at: Time.now
        )
        employee_answer4.submission.update!(
          assessment: assessment,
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
    end
  end

  context 'with two dissimilar self assessment submissions' do
    let!(:answer3) { create(:answer, :progress, question: answer.question) }

    before do
      answer3.question.update!(section_id: answer.question.section.id)
      answer.submission.update!(
        assessment: assessment,
        submitted_at: Time.now
      )
      answer3.submission.update!(
        assessment: assessment,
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
          submitted_at: Time.now
        )

        sign_in_and_otp user
        visit '/'
        close_assessment!
      end
    end
  end

  context 'with 7 employees' do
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
    let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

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
          sexuality: :lgbq,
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

    after do
      Rails.configuration.minimum_granularity = original_minimum_granularity
    end

    it 'should display top 3 and bottom 3 demographics for a question', js: true do
      resize_to 1920, 4000 do
        find("#expand-section-#{question.section.number}-question-scores").click
        find("#expand-#{question.id}").click

        expect(page).to have_text('Demographic breakdown')
        expect(page).to have_text('Groups who responded most negatively:')
        expect(page).to have_text('Groups who responded most positively:')
        # I've also picked a group, here, to try and cover that too.
        expect(page).to have_css('.test-top-3-label', text: 'Parents, guardians and carers')
        expect(page).to have_css('.test-top-3-label', text: 'Women')

        expect(page).to have_css('.test-bottom-3-label', text: 'Men')
      end
    end

    it 'should display all demographics for a question', js: true do
      resize_to 1920, 4000 do
        find("#expand-section-#{question.section.number}-question-scores").click
        find("#expand-#{question.id}").click

        expect(page).to have_text('All demographics')
        find('.test-all-demographics-tab-link').click

        expect(page).to have_css('.test-all-demographics-label', text: 'Parents, guardians and carers')
      end
    end

    it 'renders all demographics in top 3 / bottom 3 by default', js: true do
      resize_to 1920, 4000 do
        find("#expand-section-#{question.section.number}-question-scores").click
        find("#expand-#{question.id}").click

        # Wait for it to load
        expect(page).not_to have_text 'Loading...'
        # There are multiple on the page hidden, find the one that is not obscured
        all = all('.test-filter-all', obscured: false).first

        expect(all.checked?).to be true
      end
    end

    it 'can filter by demographic', js: true do
      Rails.configuration.minimum_granularity = 6
      resize_to 1920, 4000 do
        find("#expand-section-#{question.section.number}-question-scores").click
        find("#expand-#{question.id}").click

        # Wait for it to load
        expect(page).not_to have_text 'Loading...'

        # Expect to see men strongly disagree
        expect(page).to have_css('.test-bottom-3-label', text: 'Men')
        # There are multiple on the page hidden, find the one that is not obscured
        filter = all('.test-filter-sexuality', obscured: false).first

        filter.click
        # page should have transitioned to all demographics as there are less than 6
        expect(page).to have_css('.test-all-demographics-label', text: 'Heterosexual')
        expect(page).not_to have_css('.test-bottom-3-label', text: 'Men')

        # Click All filter
        find('.test-filter-all', obscured: false).click

        # Expect to see men again, page should have transitioned back to top 3 bottom 3
        expect(page).to have_css('.test-bottom-3-label', text: 'Men')
      end
    end

    it 'does not show results below the minimum granularity after filtering by demographics', js: true do
      Rails.configuration.minimum_granularity = 4
      resize_to 1920, 4000 do
        find("#expand-section-#{question.section.number}-question-scores").click
        find("#expand-#{question.id}").click

        # Wait for it to load
        expect(page).not_to have_text 'Loading...'

        # There are multiple on the page hidden, find the one that is not obscured
        filter = all('.test-filter-sexuality', obscured: false).first
        filter.click
        # should be 3 happy LGBQ+s and 4 unhappy Heterosexuals! expect LGBQ+ to be hidden
        expect(page).not_to have_css('.test-top-3-label', text: 'LGBQ+')
        expect(page).to have_css('.test-all-demographics-label', text: 'Heterosexual')
      end
    end

    it 'shows a message if there is no data above the minimum granularity', js: true do
      Rails.configuration.minimum_granularity = 6
      resize_to 1920, 4000 do
        find("#expand-section-#{question.section.number}-question-scores").click
        find("#expand-#{question.id}").click

        # Wait for it to load
        expect(page).not_to have_text 'Loading...'

        # There are multiple on the page hidden, find the one that is not obscured
        filter = all('.test-filter-sexuality', obscured: false).first
        filter.click
        # should be 3 happy LGBQ+s and 4 unhappy Heterosexuals! expect LGBQ+ to not be hidden
        expect(page).not_to have_css('.test-top-3-label', text: 'LGBQ+')
        expect(page).not_to have_css('.test-bottom-3-label', text: 'Heterosexual')
        expect(page).to have_text('Demographic groups representing fewer than 6 employees cannot be displayed, as to protect their anonymity.')
      end
    end
  end
end
