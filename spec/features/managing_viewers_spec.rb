require 'rails_helper'

RSpec.describe 'Managing organisation viewers', type: :feature do
  let!(:assessment) { create :assessment, :employee_assessment_launched }
  let!(:org) { assessment.organisation }
  let(:password) { FFaker::Internet.password(20) }

  context 'with an organisation owner' do
    before do
      sign_in_and_otp org.owner
      visit assessment_self_assessment_results_path(assessment)
      click_link 'Manage viewers'
    end

    context 'with a permitted email' do
      let!(:email) { "abigail@#{org.permitted_domains}" }

      context 'not already associated with a user' do
        before do
          fill_in 'organisation_viewers', with: email
          click_button 'Update'
        end

        it 'creates the organisation viewer and sends an email' do
          expect(page).to have_text 'Viewers successfully updated!'
          expect(org.viewers.pluck(:email)).to include(email)
          sign_out org.owner
          open_email(email)
          visit_in_email 'Follow this link'
          expect(page).to have_text 'Set your password'
          fill_in 'user_password', with: password
          fill_in 'user_password_confirmation', with: password
          click_button 'Set my password'
          # Make Capybara wait for the page to load...
          expect(page).to have_text 'Upgrade your security'
          otp_secret = page.find('#otp_secret', visible: false).value
          totp = ROTP::TOTP.new(otp_secret)
          otp = totp.now
          fill_in :otp_attempt, with: otp
          click_button 'Submit'
        end

        context 'permitted viewers log in when they confirm their email' do
          before do
            sign_out org.owner
            open_email(email)
            visit_in_email 'Follow this link'
            fill_in 'user_password', with: password
            fill_in 'user_password_confirmation', with: password
          end

          it 'sends an event to Mixpanel' do
            # Remove previous tracking from the logs
            $tracker_log = []
            expect {
              click_button 'Set my password'
            }.to change { $tracker_log.length }.by 4
          end

          it 'sends an event to Mixpanel with the correct user role' do
            # Remove previous tracking from the logs
            $tracker_log = []
            click_button 'Set my password'
            permitted_viewer = User.last
            # Check the event and its properties are correct
            parsed_event_message = parse_mixpanel_message(:event)
            expect(parsed_event_message['data']['event']).to eq('Log in')
            expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{permitted_viewer.id}")
            expect(parsed_event_message['data']['properties'].dig('User role')).to eq('Viewer')
            expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(permitted_viewer.organisation.name)
            expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(permitted_viewer.organisation.organisation_type.capitalize)
          end
        end
      end

      context 'aleady associated with a user' do
        let!(:user) { create :user, :confirmed, email: email }

        it 'updates the user and sends an email' do
          fill_in 'organisation_viewers', with: email
          click_button 'Update'
          expect(page).to have_text 'Viewers successfully updated!'
          expect(org.viewers).to include(user)
          sign_out org.owner
          open_email(email)
          visit_in_email 'Sign in to the GEC'
        end
      end
    end

    context 'removing a viewer' do
      let!(:viewer) { create :user, viewable_organisation_id: org.id }

      it 'works' do
        expect(org.viewers).to include(viewer)
        fill_in 'organisation_viewers', with: ''
        click_button 'Update'
        expect(page).to have_text 'Viewers successfully updated!'
        expect(org.viewers).to_not include(viewer)
      end
    end

    context 'entering an email with an invalid domain' do
      it 'shows an error' do
        fill_in 'organisation_viewers', with: 'abigail@randomdomain.com'
        click_button 'Update'
        error = 'An error occurred - all emails must end with one of your '\
                "organisation's permitted domains."
        expect(page).to have_text error
      end
    end

    context 'entering an email of a viewer of another organisation' do
      let(:email) { "abigail@#{org.permitted_domains}" }
      let(:another_org) do
        create :organisation, permitted_domains: org.permitted_domains
      end
      let(:viewer) do
        create :user, email: email, viewable_organisation_id: another_org.id
      end

      it 'shows an error' do
        fill_in 'organisation_viewers', with: viewer.email
        click_button 'Update'
        error = "#{viewer.email} is already a viewer of another viewer for "\
                'another organisation. Please remove them from the list.'
        expect(page).to have_text error
      end
    end
  end

  context 'as a viewer' do
    let(:viewer) { create :user, :confirmed, viewable_organisation_id: org.id }

    before do
      sign_in_and_otp viewer
      visit viewers_path
    end

    it 'redirects and shows an error' do
      expect(page).to_not have_text 'Permitted result viewers'
      expect(page).to have_text 'You do not have permission to do that'
    end
  end
end
