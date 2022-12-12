require 'rails_helper'

RSpec.feature 'Admin access', type: :feature do
  let!(:user) { FactoryBot.create :user, email: 'jonathan@example.com' }
  let!(:user2) { FactoryBot.create :user, email: 'lizzie@example.com' }

  context 'signing in as an admin' do
    let!(:admin) { FactoryBot.create :admin, :previously_signed_in }

    before do
      admin_sign_in_and_otp admin
      visit admins_users_path
    end

    it 'shows you a list of users' do
      expect(page).to have_content user.email
    end

    it 'shows the Admin banner' do
      expect(page).to have_content 'You are in Admin mode.'
    end

    it 'list of users can be filtered' do
      expect(page).to have_content user.email
      expect(page).to have_content user2.email
      fill_in 'q', with: 'lizzie'
      click_button 'Search'
      expect(page).to_not have_content user.email
      expect(page).to have_content user2.email
    end

    context 'with an assessment in the :self_assessment_closed state' do
      let!(:user3) { FactoryBot.create :user, :confirmed }

      before do
        # TODO: rever back once business code is removed
        create_self_assessment_closed_assessment_for_schools!(user3)
        # Refresh the page
        visit admins_users_path
      end

      it 'the admin can impersonate users' do
        click_button(id: "test-impersonate-user-#{user3.id}")
        expect(page).to have_content 'You are in Admin mode.'
        expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        href = launch_employee_assessments_assessment_path(user3.owner_of.current_assessment)
        expect(page).to have_link('Launch Assessment', href: href)
      end

      it 'the banner changes based on context' do
        visit root_path
        expect(page).to have_content 'You are in Admin mode.'
        click_link 'Visit dashboard'
        click_button(id: "test-impersonate-user-#{user3.id}")
        expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        href = launch_employee_assessments_assessment_path(user3.owner_of.current_assessment)
        expect(page).to have_link('Launch Assessment', href: href)
        click_link 'Stop impersonating this user'
        expect(page).to_not have_content "You (#{admin.email}) are signed in as #{user3.email}"
        expect(current_path).to eq admins_users_path
      end

      it 'the admin can stop impersonating a user' do
        click_button(id: "test-impersonate-user-#{user3.id}")
        expect(page).to have_content 'You are in Admin mode.'
        expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        click_link(href: stop_impersonating_user_path(user3))
        expect(page).to have_content 'You are in Admin mode.'
        expect(page).to_not have_content "You (#{admin.email}) are signed in as #{user3.email}"
        expect(page).to have_content user.email
        expect(page).to have_content user2.email
      end

      it 'the admins cannot view the admin page while impersonating a user' do
        click_button(id: "test-impersonate-user-#{user3.id}")
        visit admins_users_path
        expect(page).to have_content 'You cannot visit the Admin page while impersonating a User.'
      end

      context "Mixpanel does not track impersonated user's actions:" do
        let(:dashboard_business_resource_title) { 'TEST Dashboard - Education resource' }

        before do
          click_button('Actions', id: "actions-for-user-#{user3.id}")
          click_button(id: "test-impersonate-user-#{user3.id}")
          expect(page).to have_content 'You are in Admin mode.'
          expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        end

        it 'viewing self assessment results' do
          expect { click_link 'View full results' }.to change { $tracker_log.length }.by 0
        end

        it 'viewing resources' do
          visit resources_path
          resource_link = all("##{dashboard_business_resource_title.parameterize}").first
          expect { resource_link.click }.to change { $tracker_log.length }.by 0
        end

        context 'with an assessment in the :employee_assessment_processed state' do
          let!(:answer) { create(:answer, :likert) }
          let!(:action_plan_item) { create :action_plan_item, organisation: user3.organisation }
          before do
            assessment = user3.organisation.assessments.last
            assessment.transition_to! :employee_assessment_launched

            answer.submission.update!(assessment: assessment, submitted_at: Time.now)
            answer.answer_value.update!(chosen_option: :agree)
            answer.question.section.update(survey: assessment.employee_survey)
            visit root_path
            close_assessment!
          end

          it 'viewing employee results' do
            expect {
              click_link(title: 'View full employee results')
            }.to change { $tracker_log.length }.by 0
          end

          it 'downloading gec grade' do
            expect(page).to_not have_content("You can now display your GEC Membership Mark for #{Date.today.year}")
            expect(page).to have_content("You have been awarded GOLD for #{Date.today.year}")
            click_link 'Your Mark explained'

            expect {
              within('#gold-mark-test') { click_link 'Download Assets' }
            }.to change { $tracker_log.length }.by 0
          end

          it 'adding action plan item', js: true do
            visit action_plan_path
            expect(page).to have_content 'Your Progress'
            expect(page).to have_button 'Add custom item'
            # Open the modal
            click_button 'Add custom item'
            expect(page).to have_css('.modal')

            # Fill in additional details
            expect do
              within '.modal' do
                fill_in 'action_plan_item[due_date]', with: Date.tomorrow
                select 'High', from: 'action_plan_item[severity]'
                select 'Education', from: 'action_plan_item[category]'
                fill_in 'action_plan_item[title]', with: 'Title'
                fill_in 'action_plan_item[notes]', with: 'notes'
                click_button 'Add to plan'
              end

              expect(page).not_to have_css('.modal')
              expect(page).to have_text 'Title'
            end.to change { $tracker_log.length }.by 0
          end

          it 'marking action plan item as complete/incomplete' do
            visit action_plan_path
            expect(page).to have_content action_plan_item.title

            expect {
              click_button("#{action_plan_item.id}-mark-completed", match: :first)
              expect(page).to have_text 'Item updated'
            }.to change {
              $tracker_log.length
            }.by 0

            visit '/action_plan?active_tab=1'
            expect(page).to have_content action_plan_item.title

            expect {
              click_button("#{action_plan_item.id}-mark-incomplete", match: :first)
              expect(page).to have_text 'Item updated'
            }.to change {
              $tracker_log.length
            }.by 0
          end
        end
      end
    end
  end

  context 'signing in as an admin for the first time' do
    let!(:admin) { FactoryBot.create :admin }

    before do
      visit new_admin_session_path
    end

    it 'sets up OTP and then shows you a list of users' do
      # First login
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      # Then set up the OTP
      # Get the secret from the hidden input field. It's a bit sneaky but easier
      # than scanning the QR code...
      otp_secret = page.find('#otp_secret', visible: false).value
      totp = ROTP::TOTP.new(otp_secret)
      otp = totp.now
      fill_in :otp_attempt, with: otp
      click_button 'Submit'

      expect(page).to have_content user.email
    end

    it 'the admin is prompted again if they fail to setup their OTP correctly' do
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      expect(page).to have_content 'Set up an OTP for your Admin account'

      fill_in :otp_attempt, with: 'Not a OTP'
      click_button 'Submit'

      expect(page).to have_content 'Set up an OTP for your Admin account'

      otp_secret = page.find('#otp_secret', visible: false).value
      totp = ROTP::TOTP.new(otp_secret)
      otp = totp.now
      fill_in :otp_attempt, with: otp
      click_button 'Submit'

      expect(page).to have_content user.email
    end

    it 'the admin cannot skip past the OTP setup' do
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      expect(page).to have_content 'Set up an OTP for your Admin account'

      visit admins_users_path

      expect(page).to have_content 'Set up an OTP for your Admin account'
      expect(page).to have_current_path new_admins_otp_secret_path
    end
  end
end
