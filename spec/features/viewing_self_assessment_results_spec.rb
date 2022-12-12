# can be updated for specifically for schools
require 'rails_helper'

RSpec.describe 'Viewing self assessment results', type: :feature do
  let!(:organisation) { FactoryBot.create :organisation, :school }
  let!(:answer) { create(:answer, :progress2) }
  let(:user) { answer.submission.result.user }
  let!(:assessment) { answer.submission.assessment }
  let(:question) { answer.question }
  let(:survey) { assessment.representative_survey }
  let(:educational_setting_type) { EducationalSettingType.names.sample }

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
      sign_in_and_otp user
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
        let!(:country) { create :country }
        let(:gender_pay_gap) { 0 }
        let(:reason_for_signup) { FFaker::Company.catch_phrase }

        before do
          click_link 'Complete profile'
          select country.name
          fill_in 'organisation_urn', with: '111111'
          select educational_setting_type, from: 'organisation_educational_setting_type'
          fill_in 'organisation_website', with: FFaker::Internet.http_url
          fill_in 'organisation_cluster_chain_or_mat', with: 'No'
          check 'organisation_owner_is_senior'
          fill_in 'organisation_represented_organisation', with: FFaker::Company.name
          choose 'organisation_student_body_makeup_mixed_sex'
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

          find("#expand-section-#{question.section.number}-question-scores").click

          expect(page).to have_text(question.title)

          # Get one of the scores
          answer_count = question
            .answers
            .joins('INNER JOIN progress_values ON answers.answer_value_id = progress_values.id')
            .where(progress_values: { chosen_option: ProgressValue.chosen_options[:yes] })
            .count

          # Find the score area for this question
          question_area = page.find(
            :css,
            "#test-question-#{question.id}"
          )

          # And look for that score. This test relies on there being at least
          # one 'YES' answer, because if there are none we don't show the number
          # in the score circle.
          within(question_area) do
            section_score = find(:css, '.text-green-score')
            expect(section_score).to have_text(answer_count)
          end
        end

        context 'with a recommended resource for a question' do
          context 'if the organisation is a school' do
            let(:resource_title) { 'TEST Dashboard - Education resource' }
            let(:resource_id) { '6402216' }
            let(:section_number) { question.section.number }

            before do
              assessment.organisation.update!(organisation_type: 'school')
              answer.question.update(resource_one: resource_id)
              answer.question.section.survey.update(organisation_type: :school)
              answer.submission.assessment.organisation.update(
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
                focusing_on_whole_setting: 'Yes'
              )
              visit '/'
            end

            it 'can view recommended resources for a question', js: true do
              click_link 'View full results'
              find("#expand-section-#{section_number}-question-scores").click
              find("#expand-#{question.id}").click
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

        it 'tracks a view results event with Mixpanel' do
          expect { click_link 'View full results' }.to change {
            $tracker_log.length
          }.by 4
        end

        it 'sends correct data to Mixpanel' do
          click_link 'View full results'

          # Check the event and its properties are correct
          parsed_event_message = parse_mixpanel_message(:event)
          parsed_event_message_details = parsed_event_message['data']['properties']
          expect(parsed_event_message['data']['event']).to eq('View results')
          expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{user.id}")
          expect(parsed_event_message_details.dig('User role')).to eq('Owner')
          expect(parsed_event_message_details.dig('Results type')).to eq('Self assessment')
          expect(parsed_event_message_details.dig('Organisation name')).to eq(user.organisation.name)
          expect(parsed_event_message_details.dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)

          # Check whether profile properties are right
          # 1. Check first time the results were viewed - (set_once)
          parsed_profile_message = parse_mixpanel_message(:profile_update, '$set_once')
          expect(parsed_profile_message['data']['$set_once'].dig('First results viewed').to_date).to eq(Date.current)

          # 2. Check number of times the results were viewed - (increment)
          parsed_profile_message = parse_mixpanel_message(:profile_update, '$add')
          expect(parsed_profile_message['data']['$add'].dig('Number of results viewed')).to eq(1)

          # 3. Check the rest of people properties - (set)
          parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set"')
          parsed_profile_message_details = parsed_profile_message['data']['$set']
          expect(parsed_profile_message_details.dig('$email')).to eq(user.email)
          expect(parsed_profile_message_details.dig('Last results viewed').to_date).to eq(Date.current)
          expect(parsed_profile_message_details.dig('User role')).to eq('Owner')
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
