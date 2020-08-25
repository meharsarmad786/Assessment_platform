require 'rails_helper'

RSpec.describe 'Viewing self assessment results', type: :feature do

  context 'with answers in the DB' do
    let!(:answer) { create(:answer, :progress) }
    let(:user) { answer.submission.result.user }
    let!(:assessment) { answer.submission.assessment }
    let(:question) { answer.question }

    context 'if the user is signed in' do
      before do
        # The user must be the organisation owner.
        assessment.organisation.update!(owner: user)
        assessment.transition_to! :self_assessment_launched
        sign_in user
        visit '/'
      end

      context 'when the assessment has not been closed for self-assessment' do
        it 'cannot see an overview of the results on the dashboard' do
          expect(page).to have_content 'Your results will appear here'
          expect(page).to_not have_content 'Here are your Self-Assessment results'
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
            expect(page).to_not have_content 'Here are your Self-Assessment results'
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
            expect(page).to have_content 'Here are your Self-Assessment results'
          end

          context 'with a tickbox question answered' do
            let!(:tick_answer) { create(:answer, :rep_tick) }
            
            before do
              # tie it into the assessment we're looking at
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

          it 'shows the full results on the results page' do
            click_link 'View full results'
            expect(page).to have_content 'Your representatives are finished'
            expect(page).to have_content 'Take a detailed look at your employer results'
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

          context 'with a "do now" question' do
            before do
              question.update!(do_now: true)
              answer.answer_value.update!(chosen_option: :no)
            end

            it 'shows a flag' do
              click_link 'View full results'
              expect(page).to have_css('.test-flag')
            end
          end

          context 'filtering results' do
            let!(:locations) { FactoryBot.create_list :location, 2, organisation: assessment.organisation }

            it 'does not work without representatives' do
              visit '/'
              click_link 'View full results'
              expect(page).to_not have_button 'Filter results'
            end

            context 'with representatives' do
              let!(:rep) { create :user, name: FFaker::Name.name }
              let!(:answer_2) { create(:answer, :progress, question: answer.question) }

              before do
                # Set the two reps
                locations.first.update(representative: user)
                locations.second.update(representative: rep)
                answer.submission.update(location: locations.first)
                answer_2.submission.update(location: locations.second, submitted_at: Time.now, assessment: assessment)
                answer_2.answer_value.update!(chosen_option: :yes)
              end

              it 'can filter results', js: true do
                visit '/'
                click_link 'View full results'
                expect(page).to have_content 'Filter Results'
                expect(page).to_not have_link 'Clear filters'

                section_score = find(:css, ".border-green-score")

                # Check we have both answers visible first
                expect(section_score).to have_text('2')

                # Apply a filter.
                click_button 'Filter results'
                click_button 'Location'
                check locations.first.name
                within ('.modal') do
                  click_button 'Filter results'
                end
                expect(section_score).to have_text('1')

                # And clear the filters.
                click_link 'Clear filters'
                expect(section_score).to have_text('2')
              end

              it 'shows the responses of the reps', js: true do
                visit '/'
                click_link 'View full results'
                find('#js-test-reveal-questions').click
                find('#js-test-reveal-representatives').click
                location_row = find("#js-test-location_id-#{locations.second.id}")
                expect(location_row).to have_text locations.second.representative.name
                expect(location_row).to have_text locations.second.name
                expect(location_row).to have_css '#test-response-green'
              end

              it 'can filter away representatives responses', js: true do
                visit '/'
                click_link 'View full results'
                expect(page).to have_content 'Filter Results'
                expect(page).to_not have_link 'Clear filters'

                find('#js-test-reveal-questions').click
                find('#js-test-reveal-representatives').click

                expect(page).to have_css "#js-test-location_id-#{locations.first.id}"

                # Apply a filter.
                click_button 'Filter results'
                click_button 'Location'
                check locations.second.name
                within ('.modal') do
                  click_button 'Filter results'
                end

                find('#js-test-reveal-questions').click
                find('#js-test-reveal-representatives').click

                expect(page).to_not have_css "#js-test-location_id-#{locations.first.id}"
                expect(page).to have_css "#js-test-location_id-#{locations.second.id}"

                # And clear the filters.
                click_link 'Clear filters'

                # This sleep is needed. TODO: Find out why the test fails without the sleep.
                sleep 0.1
                find('#js-test-reveal-questions').click
                find('#js-test-reveal-representatives').click

                expect(page).to have_css "#js-test-location_id-#{locations.first.id}"
                expect(page).to have_css "#js-test-location_id-#{locations.second.id}"
              end

              context 'with a do now question' do
                before do
                  answer.question.update!(do_now: true)
                  answer.answer_value.update!(chosen_option: :no)
                end

                it 'has a tooltip showing the location that gave a bad answer', js: true do
                  visit '/'
                  click_link 'View full results'
                  find('.expand-button').click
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
      end
    end

    context 'if the user is not signed in' do
      it 'does not show any results' do
        visit "assessments/#{assessment.id}/self_assessment_results"
        expect(page).to_not have_content 'Your representatives are finished'
      end
    end
  end
end
