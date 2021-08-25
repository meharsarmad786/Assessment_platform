require 'rails_helper'

RSpec.describe 'Viewing self assessment results', type: :feature do
  let!(:answer) { create(:answer, :progress) }
  let(:user) { answer.submission.result.user }
  let!(:assessment) { answer.submission.assessment }
  let(:question) { answer.question }
  let(:survey) { assessment.representative_survey }

  before do
    # Line the surveys up
    question.section.update(survey: survey)
  end

  context 'if the user is signed in' do
    before do
      # The user must be the organisation owner.
      assessment.organisation.update!(owner: user)
      assessment.transition_to! :setting_up
      assessment.transition_to! :self_assessment_launched
      sign_in user
      visit '/'
    end

    context 'when the assessment has not been closed for self-assessment' do
      it 'cannot see an overview of the results on the dashboard' do
        expect(page).to have_content 'Your results will appear here'
        expect(page).to_not have_content 'Here are your Self Assessment results'
      end
    end

    context 'when the assessment has been closed for self-assessment' do
      before do
        answer.submission.update(submitted_at: Time.now)
        assessment.transition_to! :self_assessment_closed
        answer.answer_value.update!(chosen_option: :yes)
        visit '/'
      end

      context 'if the organisation profile has not been completed' do
        it 'cannot see the results' do
          expect(page).to have_content 'Your results will appear here'
          expect(page).to have_link 'Complete profile'
          expect(page).to_not have_content 'Here are your Self Assessment results'
        end
      end

      context 'after the organisation profile has been completed' do
        let(:industry) { Industry.names.sample }
        let(:gender_pay_gap) { 0 }
        let(:reason_for_signup) { FFaker::Company.catch_phrase }

        before do
          click_link 'Complete profile'
          select industry, from: 'organisation_industry'
          fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
          fill_in 'organisation[reason_for_signup]', with: reason_for_signup
          click_button 'Confirm'
        end

        it 'can see an overview of the results on the dashboard' do
          expect(page).not_to have_content 'Your results will appear here'
          expect(page).to have_content 'Here are your Self Assessment results'
        end

        context 'with a tickbox question answered' do
          let!(:tick_answer) { create(:answer, :rep_tick) }

          before do
            # tie it into the assessment we're looking at
            tick_answer.question.section.update!(survey: survey)
            tick_answer.submission.update!(submitted_at: Time.now, assessment: assessment)
          end

          it 'shows those results' do
            click_link 'View full results'
            within("#test-question-#{tick_answer.question.id}-option-0") do
              expect(page).to have_text('0%')
            end
          end

          context 'if someone gives positive answers' do
            let!(:tick_answer2) { create(:answer, :rep_tick, question: tick_answer.question) }

            before do
              # Submit it! And tie it to this assessment.
              tick_answer2.submission.update!(submitted_at: Time.now, assessment: assessment)
              options = tick_answer2.answer_value.options
              options.each do |key, _|
                options[key] = 1
              end
              tick_answer2.answer_value.update!(options: options)
            end

            it 'shows the percentage result' do
              click_link 'View full results'

              within("#test-question-#{tick_answer.question.id}-option-0") do
                expect(page).to have_text('50%')
              end
            end
          end
        end

        it 'shows the full results on the results page', js: true do
          click_link 'View full results'
          expect(page).to have_content 'Your Self Assessment is finished'
          expect(page).to have_content 'Take a detailed look at your results'

          click_on "Expand section #{question.section.number} questions"

          expect(page).to have_text(question.title)

          # Get one of the scores
          answer_count = question.
            answers.
            joins('INNER JOIN progress_values ON answers.answer_value_id = progress_values.id').
            where(progress_values: {chosen_option: ProgressValue.chosen_options[:yes]}).
            count

          # Find the score area for this question
          question_area = page.find(
            :css,
            "#test-question-#{question.id} .test-scores"
          )

          # And look for that score. This test relies on there being at least
          # one 'YES' answer, because if there are none we don't show the number
          # in the score circle.
          within(question_area) do
            section_score = find(:css, ".border-green-score")
            expect(section_score).to have_text(answer_count)
          end
        end

        context 'with a recommended resource for a question' do
          let(:resource_title) { 'TEST Dashboard - Business resource' }
          let(:resource_id) { '6402214' }

          before do
            answer.question.update(resource_one: resource_id)
          end

          it 'can view recommended resources for a question', js: true do
            click_link 'View full results'
            find('.js-test-reveal-questions').click
            find('.js-test-reveal-question-details').click
            expect(page).to have_content resource_title
          end

          context 'if the organisation is a school' do
            let(:resource_title) { 'TEST Dashboard - Education resource' }
            let(:resource_id) { '6402216' }

            before do
              answer.question.update(resource_one: resource_id)
              answer.question.section.survey.update(organisation_type: :school)
              answer.submission.assessment.organisation.update(
                organisation_type: :school,
                urn: '1234',
                educational_setting_type: EducationalSettingType.names.sample,
                website: FFaker::Internet.http_url,
                cluster_chain_or_mat: 'no',
                student_body_makeup: :mixed_sex,
                owner_is_senior: true,
                represented_organisation: FFaker::Company.name
              )
              answer.submission.assessment.update(
                age_phase: "'Key Stage 4'",
                students_on_role: rand(1000),
                full_time_staff: rand(1000),
                part_time_staff: rand(1000),
                cluster_is_using_gec: false,
                existing_equalities_policy: false,
                focusing_on_whole_setting: "Yes"
              )
              visit '/'
            end

            it 'can view recommended resources for a question', js: true do
              click_link 'View full results'
              find('.js-test-reveal-questions').click
              find('.js-test-reveal-question-details').click
              expect(page).to have_content resource_title
            end
          end
        end

        context 'with an important question' do
          before do
            question.update!(important: true)
            answer.answer_value.update!(chosen_option: :no)
          end

          it 'shows a flag' do
            click_link 'View full results'
            expect(page).to have_css('.test-flag')
          end
        end

        context 'with location reps and a do now question' do
          let!(:locations) { FactoryBot.create_list :location, 2, assessment: assessment }
          let!(:rep) { create :user, name: FFaker::Name.name }
          let!(:answer_2) { create(:answer, :progress, question: answer.question) }

          before do
            # Set the two reps
            locations.first.update(representative: user)
            locations.second.update(representative: rep)
            answer.submission.update(location: locations.first)
            answer_2.submission.update(location: locations.second, submitted_at: Time.now, assessment: assessment)
            answer_2.answer_value.update!(chosen_option: :yes)
            answer.question.update!(important: true)
            answer.answer_value.update!(chosen_option: :no)
          end

          it 'has a tooltip showing the location that gave a bad answer', js: true do
            visit '/'
            click_link 'View full results'
            find('.js-test-reveal-questions').click
            within "#test-question-#{answer.question.id}" do
              location = locations.first.name
              expect(page).to_not have_text(location)
              find("[data-target='tooltip.trigger']").click
              expect(page).to have_text(location)
            end
          end
        end
      end
    end
  end

  context 'if the user is not signed in' do
    it 'does not show any results' do
      visit "assessments/#{assessment.id}/self_assessment_results"
      expect(page).to_not have_content 'Your Self Assessment is finished'
    end
  end
end
