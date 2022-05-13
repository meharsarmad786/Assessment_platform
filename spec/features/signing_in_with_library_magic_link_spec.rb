require 'rails_helper'

RSpec.describe 'Signing in with a library magic link' do
  include ActiveSupport::Testing::TimeHelpers

  let!(:assessment) { create(:assessment, :employee_assessment_launched) }
  let(:organisation) { assessment.organisation }
  let(:domain) { organisation.permitted_domains }

  context 'with a work email' do
    let(:email) { FFaker::Internet.email.gsub(/@.+$/, "@#{domain}") }

    it 'works' do
      visit new_library_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      open_email(email)
      visit_in_email('Login to the GEC Library')
      expect(page).to have_text('GEC Library')
      expect(page).to have_text('TEST Category-1 Dashboard - Business resource')
    end

    it 'tracks a sign in event with Mixpanel' do
      visit new_library_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      open_email(email)
      expect {
        visit_in_email('Login to the GEC Library')
      }.to change {
        $tracker_log.length
      }.by 4
    end

    it 'sends an event to Mixpanel with the correct data' do
      visit new_library_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      open_email(email)
      visit_in_email('Login to the GEC Library')

      # Check whether event properties are right
      tracked_event = $tracker_log.find do |event|
        event[:type] == :event
      end
      parsed_event_message = JSON.parse(tracked_event[:message])

      # Look at message data, specifically the event name
      expect(parsed_event_message['data']['event']).to eq('Log in')

      # Look at event properties
      parsed_event_message_details = parsed_event_message['data']['properties']
      employee = organisation.employees.find_or_create_by!(email: email)

      expect(parsed_event_message_details.dig('distinct_id')).to eq("employee-#{employee.id}")
      expect(parsed_event_message_details.dig('User role')).to eq('Employee')

      # Check whether profile properties are right
      # 1. Check first login - (set_once)
      tracked_profile = $tracker_log.find do |event|
        event[:type] == :profile_update &&
        event[:message].include?('$set_once')
      end
      parsed_profile_message = JSON.parse(tracked_profile[:message])
      expect(parsed_profile_message['data']['$set_once'].dig('First login').to_date).to eq(Date.current)

      # 2. Check number of logins - (increment)
      tracked_profile = $tracker_log.find do |event|
        event[:type] == :profile_update &&
        event[:message].include?('$add')
      end
      parsed_profile_message = JSON.parse(tracked_profile[:message])
      expect(parsed_profile_message['data']['$add'].dig('Number of logins')).to eq(1)

      # 3. Check the rest of people properties - (set)
      tracked_profile = $tracker_log.find do |event|
        event[:type] == :profile_update &&
        event[:message].include?('"$set":')
      end
      pp tracked_profile
      parsed_profile_message = JSON.parse(tracked_profile[:message])
      parsed_profile_message_details = parsed_profile_message['data']['$set']

      expect(parsed_profile_message_details.dig('$email')).to eq(email)
      expect(parsed_profile_message_details.dig('Last login').to_date).to eq(Date.current)
      expect(parsed_profile_message_details.dig('Organisation name')).to eq(organisation.name)
      expect(parsed_profile_message_details.dig('Organisation type')).to eq(organisation.organisation_type.capitalize)
    end

    context 'with an education organisation' do
      before do
        organisation.update(organisation_type: 'school')
      end

      it 'works' do
        visit new_library_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        visit_in_email('Login to the GEC Library')
        expect(page).to have_text('GEC Library')
        expect(page).to have_text('TEST Category-1 Dashboard - Education resource')
      end

      it 'Mixpanel receives correct organisation type' do
        visit new_library_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        visit_in_email('Login to the GEC Library')

        tracked_profile = $tracker_log.find do |event|
          event[:type] == :profile_update &&
          event[:message].include?('"$set":')
        end
        parsed_profile_message = JSON.parse(tracked_profile[:message])
        parsed_profile_message_details = parsed_profile_message['data']['$set']

        expect(parsed_profile_message_details.dig('Organisation type')).to eq(organisation.organisation_type.capitalize)
      end

      context 'if signed in employee user re-visits the library' do
        it 'Mixpanel gets sent another event' do
          visit new_library_magic_link_path(organisation)
          fill_in 'email', with: email
          click_button 'Send me a link'
          open_email(email)

          # This is the best I could come up with for simulating closing the
          # browser, i.e. getting rid of the session cookies but keeping the
          # remember me cookies around.
          expire_cookies

          # We want to test the link, not the membership expiry.
          extended_membership = Date.today + 3.years
          organisation.update!(membership_active_until: extended_membership)
          expect { visit_in_email('Login to the GEC Library') }.to change {
            $tracker_log.length
          }.by 4
        end

        context 'the accessibility period is one year' do
          before do
            visit new_library_magic_link_path(organisation)
            fill_in 'email', with: email
            click_button 'Send me a link'
            open_email(email)
            visit_in_email('Login to the GEC Library')

            # This is the best I could come up with for simulating closing the
            # browser, i.e. getting rid of the session cookies but keeping the
            # remember me cookies around.
            expire_cookies

            # We want to test the link, not the membership expiry.
            extended_membership = Date.today + 3.years
            organisation.update!(membership_active_until: extended_membership)
          end

          it 'within a year it works' do
            travel(1.year - 1.day) do
              visit resources_path
              expect(current_path).to eq resources_path
            end
          end

          it 'over a year requires them to login again' do
            travel(1.year + 1.day) do
              visit resources_path
              message = "If you're a member of staff at an organisation/school that " \
                        'uses the GEC, you need a link to access the library; ' \
                        "ask your GEC representative or champion. If you're a GEC user, " \
                        'please sign in.'
              expect(page).to have_text(message)
              expect(current_path).not_to eq resources_path
            end
          end
        end
      end
    end

    context 'when there is more than one permitted domain' do
      let(:other_domain) { FFaker::Internet.domain_name }
      let(:email) { FFaker::Internet.email.gsub(/@.+$/, "@#{other_domain}") }

      before do
        organisation.update!(permitted_domains: "#{domain},#{other_domain}")
      end

      it 'works' do
        visit new_library_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        visit_in_email('Login to the GEC Library')
        expect(page).to have_text('GEC Library')
        expect(page).to have_text('TEST Category-1 Dashboard - Business resource')
      end

      context 'when there is whitespace in the permitted domains' do
        before do
          organisation.update!(permitted_domains: "#{domain}, #{other_domain}")
        end

        it 'works' do
          visit new_library_magic_link_path(organisation)
          fill_in 'email', with: email
          click_button 'Send me a link'
          open_email(email)
          visit_in_email('Login to the GEC Library')
          expect(page).to have_text('GEC Library')
          expect(page).to have_text('TEST Category-1 Dashboard - Business resource')
        end
      end

      context 'after the membership has expired' do
        before do
          organisation.update!(membership_active_until: 1.day.ago)
        end

        it 'shows a message to say the assessment is unavailable' do
          visit new_library_magic_link_path(organisation)
          expect(page).to have_content 'Sorry, to access the Library you must have a valid membership.'
        end
      end
    end

    context 'if you take a while to click the link' do
      it 'shows an error and does not let an employee to sign in' do
        visit new_library_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        travel(1.day) do
          visit_in_email('Login to the GEC Library')
          expect(page).to have_text('valid or has expired')
        end

        # Make sure MixpanelTracker does not get triggered
        expect { visit resources_path }.to change {
          $tracker_log.length
        }.by 0

        # Make sure you also can't get in.
        message = "If you're a member of staff at an organisation/school that " \
                  'uses the GEC, you need a link to access the library; ' \
                  "ask your GEC representative or champion. If you're a GEC user, " \
                  'please sign in.'
        expect(page).to have_text(message)
      end
    end
  end

  context 'with some other email' do
    let(:email) { FFaker::Internet.email.gsub(/@.+$/, '@some.other.email') }

    it 'shows an error' do
      visit new_library_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      expect(page).to have_text('You need an organisational email address in order to access the library')
      # This isn't the _greatest_ way of testing an email isn't sent, but
      # I think it'll do for now, as this is just a safety check.
      expect do
        open_email email
      end.to raise_error(EmailSpec::CouldNotFindEmailError)
    end
  end

  context 'with an invalid email' do
    let(:email) { 'some@invalid email' }

    it 'shows an error' do
      visit new_library_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      expect(page).to have_text('Please enter a valid email address')
    end
  end

  context 'with an existing owner' do
    let!(:assessment) { create :assessment, :employee_assessment_launched }
    let!(:organisation) { assessment.organisation }
    let!(:user) { organisation.owner }
    let!(:domain) { organisation.permitted_domains }
    let!(:email) { FFaker::Internet.email.gsub(/@.+$/, "@#{domain}") }

    before { user.update!(email: email) }

    context 'that is signed in' do
      before { sign_in_and_otp user }

      it 'redirects them to the Library' do
        visit new_library_magic_link_path(organisation)

        expect(page).to have_text('You are already signed in.')
        expect(page).to have_text('TEST Category-1 Dashboard - Business resource')
      end
    end

    context 'that is not signed in' do
      before do
        sign_in_and_otp user
        sign_out user
      end

      context 'but has just signed out' do
        it 'redirect to login, then Library' do
          visit new_library_magic_link_path(organisation)
          fill_in 'email', with: email
          click_button 'Send me a link'
          expect(page).to have_text('Please sign in with your email and password.')
          fill_in 'user_email', with: user.email
          fill_in 'user_password', with: user.password
          click_button 'Sign in'
          expect(current_path).to eq resources_path
          expect(page).to have_text('TEST Category-1 Dashboard - Business resource')
        end
      end

      # last_otp_at only accurate to 30 seconds.
      # See `User#last_otp_was_at_sign_in?`
      context 'but signed out more than 30 seconds ago', js: true do
        before do
          user.update!(last_otp_at: 31.second.ago)
        end

        it 'redirect to login, then OTP, then Dashboard, then Library' do
          # Visit first so we definitely have a browser window open to resize;
          # have a feeling that otherwise it doesn't get resized back properly
          visit new_library_magic_link_path(organisation)
          resize_to 1440, 900 do
            fill_in 'email', with: email
            click_button 'Send me a link'
            # Redirects them to the main login page
            expect(page).to have_text('Please sign in with your email and password.')
            fill_in 'user_email', with: user.email
            fill_in 'user_password', with: user.password
            click_button 'Sign in'
            # Redirects them to the OTP signin page
            totp = ROTP::TOTP.new(user.otp_secret)
            otp = totp.now
            fill_in 'otp_attempt', with: otp
            click_button 'Verify'
            click_link 'GEC Library'
            # Link opens new window
            page.switch_to_window(page.windows[1])
            # Library page
            expect(current_path).to eq resources_path
            expect(page).to have_text('TEST Category-1 Dashboard - Business resource')
          end
        end
      end
    end
  end
end
