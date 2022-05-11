require 'rails_helper'

RSpec.describe 'Signup', type: :feature do
  let(:email) { FFaker::Internet.email }
  let(:password) { FFaker::Internet.password(15) }
  let(:organisation_name) { FFaker::Company.name }

  let!(:employee_business_survey) { FactoryBot.create(:survey, :business, :employee) }
  let!(:employee_school_survey) { FactoryBot.create(:survey, :school, :employee) }
  let!(:rep_business_survey) { FactoryBot.create(:survey, :business, :representative) }
  let!(:rep_school_survey) { FactoryBot.create(:survey, :school, :representative) }
  let!(:employee_business_active_survey) { ActiveSurvey.create(survey: employee_business_survey, organisation_type: employee_business_survey.organisation_type, respondent_type: employee_business_survey.respondent_type) }
  let!(:employee_school_active_survey) { ActiveSurvey.create(survey: employee_school_survey, organisation_type: employee_school_survey.organisation_type, respondent_type: employee_school_survey.respondent_type) }
  let!(:rep_business_active_survey) { ActiveSurvey.create(survey: rep_business_survey, organisation_type: rep_business_survey.organisation_type, respondent_type: rep_business_survey.respondent_type) }
  let!(:rep_school_active_survey) { ActiveSurvey.create(survey: rep_school_survey, organisation_type: rep_school_survey.organisation_type, respondent_type: rep_school_survey.respondent_type) }

  let(:mock_stripe_checkout) do
    Assessment.last.transition_to! :setting_up
    visit success_payments_path
  end

  before do
    create :survey, :employee, :business
    create :survey, :representative, :business
  end

  it 'I cannot directly visit the sign up page' do
    visit '/users/sign_up'
    expect(page).to_not have_content "Before you can make payment we need to set up your organisation's account."
    expect(page).to have_content 'Ready to jump in?'
  end

  it "doesn't let me use a weak password" do
    weedy_password = 'thegec'

    visit '/users/sign_up?num_of_respondents=10&organisation_type=business'
    fill_in 'organisation_name', with: organisation_name
    fill_in 'user_email', with: email
    fill_in 'user_password', with: weedy_password
    fill_in 'user_password_confirmation', with: weedy_password
    check('terms_and_privacy', allow_label_click: true)
    click_button 'Send confirmation'
    expect(page).to have_text 'Password not strong enough'
  end

  context 'as a business', js: true do
    before do
      visit '/'
      click_link 'Business membership'
    end

    it 'I can preview the cost' do
      expect(page).to have_content 'How much will GEC Membership be?'
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '531'
      fill_in 'num_of_respondents', with: 14_999
      click_link 'Calculate'
      expect(page).to have_content '44998'
      click_button 'Continue'
      expect(page).to have_content 'Great!'
    end

    context 'filling out the registration form correctly' do
      let(:number_of_respondents) { 12 }

      before do
        fill_in 'num_of_respondents', with: number_of_respondents
        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
      end

      it "creates surveys for an organisation's assessments" do
        expect {
          click_button 'Send confirmation'
        }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.business.count)
      end

      it 'tracks a sign up event with Mixpanel' do
        # it sends one event and then redirects to the
        # profile page which sends another one.
        expect { click_button 'Send confirmation' }.to change {
          $tracker_log.length
        }.by 2
      end

      it 'sends an event to Mixpanel with the correct data' do
        click_button 'Send confirmation'
        expect(page).to have_text 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'

        # check whether event properties are right
        tracked_event = $tracker_log.find do |event|
          event[:type] == :event
        end
        parsed_event_message = JSON.parse(tracked_event[:message])
        parsed_event_message_details = parsed_event_message['data']['properties']

        expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{User.last.id}")
        expect(parsed_event_message_details.dig('$email')).to eq(email)
        expect(parsed_event_message_details.dig('User Role')).to eq('Owner')

        # check whether profile properties are right
        tracked_profile = $tracker_log.find do |event|
          event[:type] == :profile_update
        end
        parsed_profile_message = JSON.parse(tracked_profile[:message])
        parsed_profile_message_details = parsed_profile_message['data']['$set']

        expect(parsed_profile_message_details.dig('$email')).to eq(email)
        # the time zones are different between us and mixpanel, also the seconds
        # can be different, so I am just checking the dates here.
        expect(parsed_profile_message_details.dig('$created').to_date).to eq(User.last.created_at.to_date)
        expect(parsed_profile_message_details.dig('Organisation Type')).to eq(User.last.organisation.organisation_type.capitalize)
        expect(parsed_profile_message_details.dig('Organisation Name')).to eq(organisation_name)
        expect(parsed_profile_message_details.dig('User Role')).to eq('Owner')
      end

      context 'and submitting it' do
        before do
          click_button 'Send confirmation'
        end

        it 'works' do
          expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        end

        context 'sends a confirmation email' do
          before do
            open_email(email)
          end

          it 'confirming email sends a log in event to Mixpanel' do
            expect {
              visit_in_email 'Confirm my account'
            }.to change { $tracker_log.length }.by 4
          end

          it 'and sends correct data to Mixpanel' do
            # Need to empty the $tracker_log since the Sign Up event is still logged from the tests above
            $tracker_log = []
            visit_in_email 'Confirm my account'
            # Check whether event properties are right
            tracked_event = $tracker_log.find do |event|
              event[:type] == :event
            end
            parsed_event_message = JSON.parse(tracked_event[:message])

            # Look at message data, specifically the event name
            expect(parsed_event_message['data']['event']).to eq('Log In')

            # Look at event properties, specifically the distinct_id and user role
            parsed_event_message_details = parsed_event_message['data']['properties']

            expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{User.last.id}")
            expect(parsed_event_message_details.dig('User Role')).to eq('Owner')
          end

          context 'next step is 2FA setup' do
            let!(:expected_price) do
              format(
                '%.2f',
                PriceCalculator
                  .business_cost(number_of_respondents)
                  .fdiv(100)
              )
            end

            before do
              visit_in_email 'Confirm my account'
            end

            context 'setting up 2FA' do
              before do
                # Get the secret from the hidden input field. It's a bit sneaky but easier
                # than scanning the QR code...
                otp_secret = page.find('#otp_secret', visible: false).value
                totp = ROTP::TOTP.new(otp_secret)
                otp = totp.now
                fill_in :otp_attempt, with: otp
                click_button 'Submit'
              end

              it 'works' do
                expect(page).to have_content 'Successfully configured two-factor authentication'
              end
            end

            context 'if I fail to configure two-factor authentication' do
              before do
                fill_in :otp_attempt, with: 'wrong otp'
                click_button 'Submit'
              end

              it 'lets me try again' do
                expect(page).to have_content 'The code you provided was invalid, please try again.'
                expect(page).to have_content 'Upgrade your security'
              end

              it 'does not let me start the assessment' do
                visit '/'
                expect(page).to have_content 'Upgrade your security'
              end
            end

            context 'having setup OTP' do
              before { setup_otp }

              it 'I can make payment through stripe Checkout portal' do
                expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_price}", wait: 15)
                expect(page).to have_content(email)
                mock_stripe_checkout
                expect(page).to have_content('Thank you for your payment', wait: 10)
              end

              context 'after payment' do
                before { mock_stripe_checkout }

                it 'I can see the correct number of respondents' do
                  expect(page).to have_content 'We want to display your results in a way that makes sense for your organisation.'
                  click_button 'Continue'
                  element = page.find('#test-num-of-respondents')
                  expect(element).to have_content number_of_respondents
                end
              end

              context 'after not paying and visiting the dashboard' do
                before do
                  expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_price}", wait: 15)
                  expect(page).to have_content(email)
                  # Click the cancel link. (I cannot add a helpful id to the page
                  # because it is the Stripe Checkout page.)
                  click_on(class: 'Header-BusinessLink')
                end

                xit 'accepts payment through stripe Checkout portal' do
                  expect(page).to have_content('To begin your assessment, we need to take payment.')
                  click_button 'Make Payment'
                  expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_price}", wait: 15)
                  mock_stripe_checkout
                  expect(page).to have_content('Thank you for your payment', wait: 10)
                  expect(page).to have_content 'Upgrade your security'
                end
              end
            end
          end
        end
      end
    end

    context 'if I fail to sign up properly' do
      let(:number_of_respondents) { 12 }

      before do
        fill_in 'num_of_respondents', with: number_of_respondents
        click_link 'Calculate'
        click_button 'Continue'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: 'Not the password'
        check('terms_and_privacy', allow_label_click: true)
        click_button 'Send confirmation'
      end

      it 'I am shown an appropriate error message' do
        expect(page).to have_content 'Great!'
        expect(page).to have_content "Password confirmation doesn't match Password"
      end

      it 'I can retry' do
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        click_button 'Send confirmation'
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        expect(current_path).to eq confirm_email_path
      end
    end
  end

  context 'as a school', js: true do
    before do
      create :survey, :employee, :school
      create :survey, :representative, :school
      visit '/'
      click_link 'Education membership'
      fill_in 'num_of_respondents', with: 25
      click_link 'Calculate'
      click_button 'Continue'
      expect(page).to have_content 'Great!'
      fill_in 'organisation_name', with: FFaker::Education.school
      fill_in 'user_email', with: email
      fill_in 'user_password', with: password
      fill_in 'user_password_confirmation', with: password
      check('terms_and_privacy', allow_label_click: true)
      expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.school.count)
    end

    it 'shows the awaiting confirmation page' do
      expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
      expect(current_path).to eq confirm_email_path
    end

    context 'having confirmed my email' do
      before do
        open_email(email)
        visit_in_email 'Confirm my account'
      end

      it 'takes you to the OTP setup page' do
        expect(page).to have_content('Upgrade your security')
      end

      context 'with 2FA set up' do
        before do
          expect(page).to have_content('Upgrade your security')
          setup_otp
        end

        it 'accepts payment through stripe Checkout portal' do
          expect(page).to have_css('#ProductSummary-totalAmount', text: '£250', wait: 15)
          expect(page).to have_content(email)
          mock_stripe_checkout
          expect(page).to have_content('Thank you for your payment', wait: 15)
        end

        it 'takes me straight to the final check page' do
          mock_stripe_checkout
          expect(page).to have_content "Let's just check everything is correct"
          expect(page).to have_content 25
        end
      end
    end
  end

  context 'as a Multi Trust Academy school', js: true do
    let!(:number_of_trusts) { 2 }
    let!(:expected_school_price) do
      format(
        '%.2f',
        PriceCalculator
          .school_cost(number_of_trusts, 'multi_academy_trust')
          .fdiv(100)
      )
    end
    before do
      create :survey, :employee, :school
      create :survey, :representative, :school
      visit '/'
      click_link 'Education membership'
      choose('Multi-academy trust (MAT)/ LAs')
      fill_in 'num_of_schools', with: number_of_trusts
      fill_in 'num_of_respondents', with: 2
      click_link 'Calculate'
      click_button 'Continue'
      expect(page).to have_content 'Great!'
      fill_in 'organisation_name', with: FFaker::Education.school
      fill_in 'user_email', with: email
      fill_in 'user_password', with: password
      fill_in 'user_password_confirmation', with: password
      check('terms_and_privacy', allow_label_click: true)
      expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.school.count)
    end

    it 'shows the awaiting confirmation page' do
      expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
      expect(current_path).to eq confirm_email_path
    end

    context 'having confirmed my email' do
      before do
        open_email(email)
        visit_in_email 'Confirm my account'
      end

      it 'takes you to the OTP setup page' do
        expect(page).to have_content('Upgrade your security')
      end

      context 'with 2FA set up' do
        before do
          expect(page).to have_content('Upgrade your security')
          setup_otp
        end

        it 'accepts payment through stripe Checkout portal' do
          expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_school_price}", wait: 15)
          expect(page).to have_content(email)
          mock_stripe_checkout
          expect(page).to have_content('Thank you for your payment', wait: 15)
        end

        context 'after payment' do
          before do
            visit new_payment_path
            expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_school_price}", wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
          end

          it 'takes me straight to locations page' do
            expect(page).to have_content "Let's add the different settings that you'd like to be able to view separately in your results."
            expect(page).to have_content 2
          end
        end
      end
    end
  end

  context 'as an international school', js: true do
    let!(:number_of_trusts) { 2 }
    let!(:expected_school_price) do
      format(
        '%.2f',
        PriceCalculator
          .school_cost(number_of_trusts, 'non_maintained_school')
          .fdiv(100)
      )
    end
    before do
      create :survey, :employee, :school
      create :survey, :representative, :school
      visit '/'
      click_link 'Education membership'
      choose('A Non-Maintained/ International School')
      fill_in 'num_of_schools', with: number_of_trusts
      fill_in 'num_of_respondents', with: 25
      click_link 'Calculate'
      expect(page).to have_content '500'
      click_button 'Continue'
      expect(page).to have_content 'Great!'
      fill_in 'organisation_name', with: FFaker::Education.school
      fill_in 'user_email', with: email
      fill_in 'user_password', with: password
      fill_in 'user_password_confirmation', with: password
      check('terms_and_privacy', allow_label_click: true)
      expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.school.count)
    end

    it 'shows the awaiting confirmation page' do
      expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
      expect(current_path).to eq confirm_email_path
    end

    context 'having confirmed my email' do
      before do
        open_email(email)
        visit_in_email 'Confirm my account'
      end

      it 'takes you to the OTP setup page' do
        expect(page).to have_content('Upgrade your security')
      end

      context 'with 2FA set up' do
        before do
          expect(page).to have_content('Upgrade your security')
          setup_otp
        end

        it 'accepts payment through stripe Checkout portal' do
          expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_school_price}", wait: 15)
          expect(page).to have_content(email)
          mock_stripe_checkout
          expect(page).to have_content('Thank you for your payment', wait: 15)
        end

        context 'after payment' do
          before do
            expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_school_price}", wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
          end

          it 'takes me straight to final check page' do
            expect(page).to have_content "Let's just check everything is correct"
            expect(page).to have_content 25
          end
        end
      end
    end
  end
end
