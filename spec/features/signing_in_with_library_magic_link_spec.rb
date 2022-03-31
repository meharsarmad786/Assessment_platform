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

      context 'if signed in employee user re-visits the library' do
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
      it 'shows an error' do
        visit new_library_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        travel(1.day) do
          visit_in_email('Login to the GEC Library')
          expect(page).to have_text('valid or has expired')
        end

        # Make sure you also can't get in.
        visit resources_path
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
