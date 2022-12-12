require 'rails_helper'
require 'active_support/testing/time_helpers'
include ActiveSupport::Testing::TimeHelpers

RSpec.describe 'Viewing GEC mark', type: :feature do
  let!(:section) { FactoryBot.create(:section, :school_representative, :with_questions, number: 1, survey: assessment.representative_survey) }
  let!(:section_2) { FactoryBot.create(:section, :school_representative, :with_questions, number: 2, survey: assessment.representative_survey) }
  let(:user) { FactoryBot.create :user, :confirmed }
  let(:organisation) { FactoryBot.create :organisation, :school, :complete_with_info2, owner: user }
  let!(:assessment) { FactoryBot.create :assessment, :setting_up }
  let(:mark_license_copy) { 'You can display your GEC Mark, in its original form, on your website and marketing materials.' }

  context 'as an organisation owner' do
    before do
      assessment.update(organisation: organisation)
      sign_in_and_otp user
    end

    context 'before completing the self-assessment' do
      before do
        visit '/'
      end
      it 'the dashboard shows the placeholder mark widget' do
        expect(page).to have_content('Your GEC Mark will appear here')
        expect(page).to_not have_content mark_license_copy
      end
    end

    context 'after completing the self-assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        visit '/'
      end

      it 'the dashboard shows the Membership widget' do
        expect(page).to_not have_content('Your GEC mark will appear here')
        expect(page).to have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
      end

      it 'the user can visit the Mark information page and download assets' do
        click_link 'Your Mark explained'
        expect(page).to have_content mark_license_copy
        click_link 'Download Assets'
      end

      it 'sends an event to mixpanel with the mark type' do
        click_link 'Your Mark explained'

        expect {
          click_link 'Download Assets'
        }.to change { $tracker_log.length }.by 1

        parsed_event_message = parse_mixpanel_message(:event)
        expect(parsed_event_message['data']['event']).to eq('Download mark')
        expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
        expect(parsed_event_message['data']['properties'].dig('Mark type')).to eq('Member')
        expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
        expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)
      end

      it 'with the last year assessment, the user can visit the Mark information page but cannot download their official member badge' do
        assessment.state_machine.last_transition.update(created_at: 1.year.ago)
        click_link 'Your Mark explained'
        expect(page).to have_content mark_license_copy
        expect(page).to_not have_link 'Download Assets', href: official_member_assessment_path(assessment)
      end
    end

    context 'after launching the employee assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
        visit '/'
      end

      it 'the dashboard shows the Membership widget' do
        expect(page).to_not have_content('Your GEC Mark will appear here')
        expect(page).to have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
      end

      it 'the user can visit the Mark information page and download assets' do
        click_link 'Your Mark explained'
        expect(page).to have_content mark_license_copy
        click_link 'Download Assets'
      end

      it 'sends an event to mixpanel with the mark type' do
        click_link 'Your Mark explained'

        expect {
          click_link 'Download Assets'
        }.to change { $tracker_log.length }.by 1

        parsed_event_message = parse_mixpanel_message(:event)
        expect(parsed_event_message['data']['event']).to eq('Download mark')
        expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
        expect(parsed_event_message['data']['properties'].dig('Mark type')).to eq('Member')
        expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
        expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)
      end
    end

    context 'after closing the employee assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
      end

      context 'with only positive answers' do
        let!(:answer) { create(:answer, :likert) }
        before do
          answer.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer.answer_value.update!(chosen_option: :agree)
          answer.question.section.update(survey: assessment.employee_survey)
          visit '/'
          close_assessment!
        end

        it 'the dashboard shows the GEC GOLD widget' do
          expect(page).to_not have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
          expect(page).to have_content("You have been awarded GOLD for #{Date.today.year}")
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          within('#default-mark-test') do
            expect(page).to have_link 'Download Assets'
          end
          within('#gold-mark-test') { click_link 'Download Assets' }
        end

        it 'sends an event to mixpanel with the mark type' do
          click_link 'Your Mark explained'

          expect {
            within('#gold-mark-test') { click_link 'Download Assets' }
          }.to change { $tracker_log.length }.by 1

          parsed_event_message = parse_mixpanel_message(:event)
          expect(parsed_event_message['data']['event']).to eq('Download mark')
          expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
          expect(parsed_event_message['data']['properties'].dig('Mark type')).to eq('Gold')
          expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
          expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)
        end

        it 'gold mark badge cannot be downloaded if the assessment was closed and processed earlier than this year' do
          assessment.state_machine.last_transition.update(created_at: 1.year.ago)
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          within('#default-mark-test') do
            expect(page).to_not have_link(nil, { href: gold_assessment_path(assessment) })
          end
        end
      end

      context 'with only a mark of 75%' do
        let!(:answer) { create(:answer, :likert) }
        let!(:answer2) { create(:answer, :likert) }
        let!(:answer3) { create(:answer, :likert) }
        let!(:answer4) { create(:answer, :likert) }

        before do
          [answer, answer2, answer3].each do |ans|
            ans.submission.update!(assessment: assessment, submitted_at: Time.now)
            ans.answer_value.update!(chosen_option: :agree)
            ans.question.section.update(survey: assessment.employee_survey)
          end
          answer4.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer4.answer_value.update!(chosen_option: :disagree)
          answer4.question.section.update(survey: assessment.employee_survey)

          visit '/'
          close_assessment!
        end

        it 'the dashboard shows the GEC SILVER widget' do
          expect(page).to_not have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
          expect(page).to have_content("You have been awarded SILVER for #{Date.today.year}")
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          within('#default-mark-test') do
            expect(page).to have_link 'Download Assets'
          end
          within('#silver-mark-test') { click_link 'Download Assets' }
        end

        it 'sends an event to mixpanel with the mark type' do
          click_link 'Your Mark explained'

          expect {
            within('#silver-mark-test') { click_link 'Download Assets' }
          }.to change { $tracker_log.length }.by 1

          parsed_event_message = parse_mixpanel_message(:event)
          expect(parsed_event_message['data']['event']).to eq('Download mark')
          expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
          expect(parsed_event_message['data']['properties'].dig('Mark type')).to eq('Silver')
          expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
          expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)
        end

        it 'silver mark badge cannot be downloaded if the assessment was closed and processed earlier than this year' do
          assessment.state_machine.last_transition.update(created_at: 1.year.ago)
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          within('#default-mark-test') do
            expect(page).to_not have_link(nil, { href: silver_assessment_path(assessment) })
          end
        end
      end

      context 'with only a mark of 67%' do
        let!(:answer) { create(:answer, :likert) }
        let!(:answer2) { create(:answer, :likert) }
        let!(:answer3) { create(:answer, :likert) }

        before do
          [answer, answer2].each do |ans|
            ans.submission.update!(assessment: assessment, submitted_at: Time.now)
            ans.answer_value.update!(chosen_option: :agree)
            ans.question.section.update(survey: assessment.employee_survey)
          end
          answer3.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer3.answer_value.update!(chosen_option: :disagree)
          answer3.question.section.update(survey: assessment.employee_survey)
          visit '/'
          close_assessment!
        end

        it 'the dashboard shows the GEC BRONZE widget' do
          expect(page).to_not have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
          expect(page).to have_content("You have been awarded BRONZE for #{Date.today.year}")
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          within('#default-mark-test') do
            expect(page).to have_link 'Download Assets'
          end
          within('#bronze-mark-test') { click_link 'Download Assets' }
        end

        it 'sends an event to mixpanel with the mark type' do
          click_link 'Your Mark explained'

          expect {
            within('#bronze-mark-test') { click_link 'Download Assets' }
          }.to change { $tracker_log.length }.by 1

          parsed_event_message = parse_mixpanel_message(:event)
          expect(parsed_event_message['data']['event']).to eq('Download mark')
          expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
          expect(parsed_event_message['data']['properties'].dig('Mark type')).to eq('Bronze')
          expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
          expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)
        end

        it 'bronze mark badge cannot be downloaded if the assessment was closed and processed earlier than this year' do
          assessment.state_machine.last_transition.update(created_at: 1.year.ago)
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          within('#default-mark-test') do
            expect(page).to_not have_link(nil, { href: bronze_assessment_path(assessment) })
          end
        end
      end

      context 'with only a mark of 50%' do
        let!(:answer) { create(:answer, :likert) }
        let!(:answer2) { create(:answer, :likert) }

        before do
          answer.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer.answer_value.update!(chosen_option: :agree)
          answer.question.section.update(survey: assessment.employee_survey)
          answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer2.answer_value.update!(chosen_option: :disagree)
          answer2.question.section.update(survey: assessment.employee_survey)
          visit '/'
          close_assessment!
        end

        it 'the dashboard shows the Membership widget' do
          expect(page).to have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your Mark explained'
          expect(page).to have_content mark_license_copy
          click_link 'Download Assets'
        end

        it 'sends an event to mixpanel with the mark type' do
          click_link 'Your Mark explained'

          expect {
            click_link 'Download Assets'
          }.to change { $tracker_log.length }.by 1

          parsed_event_message = parse_mixpanel_message(:event)
          expect(parsed_event_message['data']['event']).to eq('Download mark')
          expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
          expect(parsed_event_message['data']['properties'].dig('Mark type')).to eq('Member')
          expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
          expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)
        end
      end

      context 'with two assessments' do
        let(:user2) { FactoryBot.create :user, :confirmed }
        let(:organisation2) { FactoryBot.create :organisation, :school, :complete_with_info2, owner: user2 }

        context 'first one a year ago' do
          let(:old_assessment) { FactoryBot.create :assessment, :setting_up }
          let(:answer1) { create(:answer, :likert) }
          let(:answer2) { create(:answer, :likert) }
          let(:answer3) { create(:answer, :likert) }
          let(:answer4) { create(:answer, :likert) }

          before do
            travel_to 1.year.ago
            old_assessment.update(organisation: organisation2)
            sign_in_and_otp user2
            old_assessment.transition_to! :self_assessment_launched
            old_assessment.transition_to! :self_assessment_closed
            old_assessment.transition_to! :employee_assessment_launched

            # with only positive answers
            [answer1, answer2, answer3, answer1, answer2].each do |ans|
              ans.submission.update!(assessment: old_assessment, submitted_at: Time.now)
              ans.answer_value.update!(chosen_option: :agree)
              ans.question.section.update(survey: old_assessment.employee_survey)
            end

            visit '/'
            close_assessment!
            travel_back
          end

          it 'does not let downloading assets' do
            click_link 'Your Mark explained'
            expect(page).to have_content mark_license_copy
            expect(page).to_not have_link 'Download Assets', href: official_member_assessment_path(old_assessment)
            expect(page).to_not have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
            expect(page).to_not have_content("You have been awarded GOLD for #{Date.today.year}")
          end

          context 'and another one in the current year' do
            let(:new_assessment) { FactoryBot.create :assessment, :setting_up }

            before do
              new_assessment.update(organisation: organisation2)
              new_assessment.transition_to! :self_assessment_launched
              new_assessment.transition_to! :self_assessment_closed
              new_assessment.transition_to! :employee_assessment_launched

              # with only a mark of 75%
              [answer1, answer2, answer3].each do |ans|
                ans.submission.update!(assessment: new_assessment, submitted_at: Time.now)
                ans.answer_value.update!(chosen_option: :agree)
                ans.question.section.update(survey: new_assessment.employee_survey)
              end
              answer4.submission.update!(assessment: new_assessment, submitted_at: Time.now)
              answer4.answer_value.update!(chosen_option: :disagree)
              answer4.question.section.update(survey: new_assessment.employee_survey)

              visit '/'
              close_assessment!
            end

            it 'shows only latest assessment results' do
              click_link 'Your Mark explained'
              expect(page).to have_content mark_license_copy
              expect(page).to_not have_content("You have been awarded GOLD for #{Date.today.year}")
              expect(page).to_not have_content("You have been awarded SILVER for #{Date.today.year}")
            end

            it 'lets download the new assessments assets' do
              click_link 'Your Mark explained'
              expect(page).to have_link 'Download Assets', href: official_member_assessment_path(new_assessment)
            end

            it 'does not let downloading the old assessments assets' do
              visit mark_information_assessment_url(old_assessment)
              expect(page).not_to have_link 'Download Assets', href: official_member_assessment_path(old_assessment)
            end
          end
        end
      end
    end
  end
end
