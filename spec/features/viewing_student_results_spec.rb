require 'rails_helper'

RSpec.describe 'Viewing student results', type: :feature do
  let!(:answer) { create(:answer, :student_likert) }
  let!(:answer2) { create(:answer, :student_likert) }
  let!(:survey) { answer.question.section.survey }
  let!(:assessment) { answer.submission.assessment }
  let(:organisation) { assessment.organisation }
  let(:owner) { organisation.owner }

  before do
    assessment.organisation.enable_student_surveys!
    assessment.update!(student_survey: survey)
    answer2.question.section.update(survey: survey)

    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
    assessment.transition_to! :employee_assessment_closed
    assessment.transition_to! :employee_assessment_processed

    assessment.launch_student_survey!
    assessment.reload

    sign_in_and_otp owner
    visit '/'
  end

  context 'before the students have submitted their responses' do
    it 'trying to view the results redirects with a nice flash message' do
      visit "/assessments/#{assessment.id}/survey_results/student"
      expect(page).to have_content 'You cannot view the survey results, there are no responses yet.'
      expect(page).to have_content 'You have launched your Student Surveys'
    end
  end

  context 'if the students have submitted their responses' do
    before do
      # The students have submitted their responses
      answer.submission.update!(assessment: assessment, submitted_at: Time.now)
      answer2.submission.update!(assessment: assessment, submitted_at: Time.now)

      visit '/'
    end

    it 'shows the Close survey widget' do
      expect(page).to have_content 'Close Survey'
    end

    it 'shows the engagement thermometer' do
      expect(page).to have_content 'Your Student Surveys have been live for'
      expect(page).to have_content 'Your completion rate is'
    end

    context 'after closing the student survey' do
      before do
        close_student_survey!

        visit "/assessments/#{assessment.id}/survey_results/student"
      end

      it 'can navigate to the student results page' do
        expect(page).to have_content 'Hey ! Your students are finished.'
      end

      it 'the results page has the section and question titles', js: true do
        find("#expand-section-#{answer.question.section.number}-question-scores").click
        find("#expand-section-#{answer2.question.section.number}-question-scores").click

        # Give the page more height; the second section might be off screen
        resize_to 1_920, 1_200 do
          expect(page).to have_content answer.question.title
          expect(page).to have_content answer.question.section.title
          expect(page).to have_content answer2.question.title
          expect(page).to have_content answer2.question.section.title
        end
      end

      context 'with a recommended resource for a question', js: true do
        let(:section_number) { answer.question.section.number }
        let(:resource_title) { 'TEST Dashboard - Education resource' }
        let(:resource_id) { '6402216' }
        let(:why_important) { 'This is some text to explain why this is important' }

        before do
          answer.question.update(resource_one: resource_id)
          answer.question.update(why_important: why_important)
          answer.question.update(resource_one: resource_id)
          # refresh the page
          visit "/assessments/#{assessment.id}/survey_results/student"
        end

        it 'can view recommended resources for a question' do
          resize_to 1920, 1200 do
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content resource_title
          end
        end

        it 'can view Why this is important text block' do
          resize_to 1920, 1200 do
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content why_important
          end
        end
      end

      context 'with multiple recommendations for a question', js: true do
        let(:section_number) { answer.question.section.number }
        let!(:recommendation_1) { create :recommendation, question: answer.question, position: 1 }
        let!(:recommendation_2) { create :recommendation, question: answer.question, position: 2 }
        let!(:recommendation_3) { create :recommendation, question: answer.question, position: 3 }
        let!(:recommendation_4) { create :recommendation, question: answer.question, position: 4 }

        context 'for a question without resources' do
          before do
            visit "/assessments/#{assessment.id}/survey_results/student"
            expect(page).to have_content 'Your students are finished'
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{answer.question.id}")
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
          let(:resource_title) { 'TEST Dashboard - Education resource' }
          let(:resource_id) { '6402214' }

          before do
            answer.question.update(resource_one: resource_id)
            visit "/assessments/#{assessment.id}/survey_results/student"
          end

          it 'can only view the recommendations not the resources', js: true do
            expect(page).to have_content 'Your students are finished'
            find("#expand-section-#{section_number}-question-scores").click
            el = find("#expand-#{answer.question.id}")
            page.scroll_to(el, :center)
            el.click
            expect(page).to have_content recommendation_1.title
            expect(page).not_to have_content resource_title
          end
        end
      end
    end

    context 'if something goes wrong when closing the assessment' do
      before do
        allow_any_instance_of(Assessment)
          .to receive(:close_student_survey!)
          .and_raise(StandardError)
      end

      it 'the user is redirected to the dashboard with an error message' do
        Sidekiq::Testing.inline! do
          click_link 'Close Survey'
          expect(page).to have_content 'Oops, something went wrong. Please try again.'
        end
        expect(page).to have_content 'Close Survey'
      end
    end

    context 'for a child question', js: true do
      context 'with no answers' do
        # Make a new question but don't answer it.
        let!(:question) { create :question, :student_likert, section: answer.question.section, parent_question: answer.question }
        let(:section_number) { question.section.number }

        it 'does not show the question', js: true do
          close_student_survey!
          visit "/assessments/#{assessment.id}/survey_results/student"
          find("#expand-section-#{section_number}-question-scores").click
          # Wait for it to load
          expect(page).to have_text answer.question.title
          expect(page).to_not have_text question.title
        end
      end

      context 'with some answers' do
        let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
        let(:section_number) { answer.question.section.number }

        before do
          # Make a new answer for a new question
          @answer = create :answer, :student_likert
          @answer.submission.update!(assessment: assessment, submitted_at: Time.now)
          # Mark that question as a child of another question that already exists
          @answer.question.update!(
            parent_question: answer.question,
            section: answer.question.section
          )
          Rails.configuration.minimum_granularity = 1
        end

        after do
          Rails.configuration.minimum_granularity = original_minimum_granularity
        end

        context 'if there are not enough answers' do
          it 'does not show the question' do
            close_student_survey!
            visit "/assessments/#{assessment.id}/survey_results/student"
            find("#expand-section-#{section_number}-question-scores").click
            # Wait for it to load
            expect(page).to have_text answer.question.title
            expect(page).to_not have_text @answer.question.title
          end
        end

        context 'if there are enough answers' do
          before do
            @answer2 = create :answer, :student_likert, question: @answer.question
            @answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
          end

          it 'does show the question' do
            close_student_survey!
            visit "/assessments/#{assessment.id}/survey_results/student"
            find("#expand-section-#{section_number}-question-scores").click
            # Wait for it to load
            expect(page).to have_text answer.question.title
            expect(page).to have_text @answer.question.title
          end
        end
      end
    end

    context 'for an important question' do
      before do
        answer.question.update! important: true
      end

      context 'if we have a minimum threshold hiding demographic results, but overall score was bad' do
        let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

        before do
          answer.answer_value.update! chosen_option: 0
          answer2.answer_value.update! chosen_option: 0
          Rails.configuration.minimum_granularity = 6
          close_student_survey!
          visit "/assessments/#{assessment.id}/survey_results/student"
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
          find("#expand-section-#{answer.question.section.number}-question-scores").click
          # Check for the flag & tooltip
          within "#test-question-#{answer.question.id}" do
            expect(page).to_not have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
            find("[data-target='tooltip.trigger']").click
            expect(page).to have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
          end
        end
      end

      context 'if the answer was bad' do
        context 'for a reverse_score: false question' do
          before do
            answer.answer_value.update!(chosen_option: 0)
            close_student_survey!
            visit "/assessments/#{assessment.id}/survey_results/student"
          end

          it 'shows a flag for the section, with a number' do
            within '.test-flag' do
              expect(page).to have_css('svg')
              expect(page).to have_text(1)
            end
          end

          it 'shows a flag next to the question, which shows a tooltip', js: true do
            # Expand the section
            find("#expand-section-#{answer.question.section.number}-question-scores").click
            # Check for the flag & tooltip
            within "#test-question-#{answer.question.id}" do
              expect(page).to_not have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
            end
          end
        end

        context 'for a reverse_score: true question' do
          before do
            answer.question.update reverse_score: true
            answer.answer_value.update!(chosen_option: 4)
            close_student_survey!
            visit "/assessments/#{assessment.id}/survey_results/student"
          end

          it 'shows a flag for the section, with a number' do
            within '.test-flag' do
              expect(page).to have_css('svg')
              expect(page).to have_text(1)
            end
          end

          it 'shows a flag next to the question, which shows a tooltip', js: true do
            # Expand the section
            find("#expand-section-#{answer.question.section.number}-question-scores").click
            # Check for the flag & tooltip
            within "#test-question-#{answer.question.id}" do
              expect(page).to_not have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
            end
          end
        end
      end

      context 'if the answer was good' do
        context 'for a reverse_score: false question' do
          before do
            answer.answer_value.update!(chosen_option: 4)
            close_student_survey!
            visit "/assessments/#{assessment.id}/survey_results/student"
          end

          it 'does not show a flag' do
            expect(page).to_not have_css('.test-flag')
          end
        end

        context 'for a reverse_score: true question' do
          before do
            answer.question.update reverse_score: true
            answer.answer_value.update!(chosen_option: 0)
            close_student_survey!
            visit "/assessments/#{assessment.id}/survey_results/student"
          end

          it 'does not show a flag' do
            expect(page).to_not have_css('.test-flag')
          end
        end
      end
    end

    context 'with two similar students' do
      before do
        demographic_data = {
          sex: :girl,
          ethnic_group: :mixed_other,
          identifies_disability_as: :neurodivergence,
          religion: :christian,
          age_group: :group_d,
          parental_status: :parent_or_guardian,
          single_parent: :no,
          socio_economic_status: :currently_lower
        }
        answer.submission.result.update(demographic_data)
        answer2.submission.result.update(demographic_data)

        visit '/'
      end

      it 'works' do
        close_student_survey!
        visit "/assessments/#{assessment.id}/survey_results/student"
      end
    end
  end

  context 'with two dissimilar students' do
    before do
      demographic_data_one = {
        sex: :girl,
        ethnic_group: :asian_or_asian_british,
        identifies_disability_as: :neurodivergence,
        religion: :christian,
        age_group: :group_d,
        parental_status: :parent_or_guardian,
        single_parent: :no,
        socio_economic_status: :currently_lower
      }

      demographic_data_two = {
        sex: :boy,
        ethnic_group: :white_any,
        identifies_disability_as: :physical,
        religion: :none,
        age_group: :group_c,
        parental_status: :prefer_not_to_say,
        single_parent: :yes,
        socio_economic_status: :never_lower
      }

      answer.submission.result.update(demographic_data_one)
      answer2.submission.result.update(demographic_data_two)

      visit '/'
    end

    it 'works' do
      close_student_survey!
      visit "/assessments/#{assessment.id}/survey_results/student"
    end
  end

  context 'with 7 students' do
    let!(:answer3) { create(:answer, :student_likert) }
    let!(:answer4) { create(:answer, :student_likert) }
    let!(:answer5) { create(:answer, :student_likert) }
    let!(:answer6) { create(:answer, :student_likert) }
    let!(:answer7) { create(:answer, :student_likert) }
    let!(:agree_answers) { [answer, answer2, answer3] }
    let!(:disagree_answers) { [answer4, answer5, answer6, answer7] }
    let!(:section) { create :section, survey: survey }
    let!(:question) { create :question, :student_likert, section: section }
    let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

    before do
      agree_answers.each do |answer|
        # Set the answer values
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer.submission.update!(
          assessment: assessment,
          submitted_at: Time.now
        )

        # Join all the answers up to the same question
        answer.update!(question: question)

        # Set the demographics different to the disagreebles
        answer.submission.result.update!({
          sex: :girl, # different
          age_group: :group_e, # different
          single_parent: :no, # different
          religion: :christian,
          ethnic_group: :black_african_caribbean_or_black_british,
          identifies_disability_as: :learning,
          parental_status: :parent_or_guardian,
          socio_economic_status: :previously_lower
        })
      end

      disagree_answers.each do |answer|
        # Set the answer values
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer.submission.update!(
          assessment: assessment,
          submitted_at: Time.now
        )

        # Join all the answers up to the same question
        answer.update!(question: question)

        # Set the demographics different to the agreebles
        answer.submission.result.update!({
          sex: :boy, # different
          age_group: :group_f, # different
          single_parent: :yes, # different
          religion: :christian,
          ethnic_group: :black_african_caribbean_or_black_british,
          identifies_disability_as: :learning,
          parental_status: :parent_or_guardian,
          socio_economic_status: :previously_lower
        })
      end

      visit '/'

      close_student_survey!
      visit "/assessments/#{assessment.id}/survey_results/student"
    end

    after do
      Rails.configuration.minimum_granularity = original_minimum_granularity
    end

    context 'after clicking on the question', js: true do
      before do
        resize_to 1920, 4000 do
          section_element = find("#expand-section-#{question.section.number}-question-scores")
          page.scroll_to(section_element, :center)
          section_element.click

          question_element = find("#expand-#{question.id}")
          page.scroll_to(question_element, :center)
          question_element.click

          # Wait for it to load
          expect(page).not_to have_text 'Loading...'
        end
      end

      it 'should display top 3 and bottom 3 demographics for a question' do
        expect(page).to have_text('Demographic breakdown')
        expect(page).to have_text('Groups who responded most negatively:')
        expect(page).to have_text('Groups who responded most positively:')
        expect(page).to have_css('.test-bottom-3-label', text: 'Boy')
        expect(page).to have_css('.test-bottom-3-label', text: 'KS5')
        expect(page).to have_css('.test-bottom-3-label', text: 'One adult')
        expect(page).to have_css('.test-top-3-label', text: 'Girl')
        expect(page).to have_css('.test-top-3-label', text: 'KS4')
        expect(page).to have_css('.test-top-3-label', text: 'Multiple adults')
      end

      it 'should display all demographics for a question' do
        expect(page).to have_text('All demographics')
        # Open the all demographics tab
        find('.test-all-demographics-tab-link').click

        visible_labels = all('.test-all-demographics-label', visible: true)
        expect(visible_labels.length).to eq(12)
      end

      it 'renders all demographics in top 3 / bottom 3 by default' do
        resize_to 1920, 4000 do
          # There are multiple on the page hidden, find the one that is not obscured
          all_checkbox = all('.test-filter-all', obscured: false).first

          expect(all_checkbox.checked?).to be true
        end
      end

      it 'can filter by demographic' do
        resize_to 1920, 4000 do
          expect(page).to have_css('.test-bottom-3-label', text: 'Boy')
          # There are multiple on the page hidden, find the one that is not obscured
          filter = all('.test-filter-age_group', obscured: false).first
          filter.click
          # Should only show age groups now
          expect(page).not_to have_css('.test-bottom-3-label', text: 'Boy')
          expect(page).to have_css('.test-bottom-3-label', text: 'KS5')
          expect(page).to have_css('.test-bottom-3-label', text: 'KS4')
        end
      end

      # To mimic not having enough results without editing the setup again
      context 'when minimum granularity is 4', js: true do
        before do
          Rails.configuration.minimum_granularity = 4
          # reload
          visit "/assessments/#{assessment.id}/survey_results/student"
          # Re-open question
          resize_to 1920, 4000 do
            find("#expand-section-#{question.section.number}-question-scores").click
            find("#expand-#{question.id}").click
            # Wait for it to load
            expect(page).not_to have_text 'Loading...'
          end
        end

        it 'does not show results below the minimum granularity after filtering by demographics' do
          resize_to 1920, 4000 do
            # There are multiple on the page hidden, find the one that is not obscured
            filter = all('.test-filter-sex', obscured: false).first
            filter.click
            # should be 3 happy girls and 4 unhappy boys expect girls to be hidden because there
            # are not enough responses from girls
            expect(page).not_to have_css('.test-top-3-label', text: 'Girl')
            expect(page).to have_css('.test-all-demographics-label', text: 'Boy')
            expect(page).to have_text('Not enough demographics to show the top and bottom three.')
          end
        end
      end
    end
  end
end
