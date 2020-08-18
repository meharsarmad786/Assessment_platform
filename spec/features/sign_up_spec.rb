require 'rails_helper'

RSpec.describe 'Signup', type: :feature, js: true do
  let(:email) { FFaker::Internet.email }
  let(:password) { FFaker::Internet.password }
  let(:organisation_name) { FFaker::Company.name }

  let(:mock_stripe_checkout) {
    Assessment.last.update!(paid_at: Time.now)
    visit success_payments_path
  }

  context 'as a business' do
    before do
      visit  '/'
      click_link 'Business membership'
    end

    it 'works' do
      expect(page).to have_content 'How much will membership cost?'
      fill_in 'num_of_respondents', with: 25
      click_link 'Calculate'
      click_button 'Continue'
      expect(page).to have_content 'Great!'
      fill_in 'organisation_name', with: organisation_name
      fill_in 'user_email', with: email
      fill_in 'user_password', with: password
      fill_in 'user_password_confirmation', with: password
      click_button 'Send confirmation'
      expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
      open_email(email)
      visit_in_email('Confirm my account')
    end

    it 'I can preview the cost' do
      expect(page).to have_content 'How much will membership cost?'
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '306'
      fill_in 'num_of_respondents', with: 14_999
      click_link 'Calculate'
      expect(page).to have_content '44997'
      click_button 'Continue'
      expect(page).to have_content 'Great!'
    end

    it 'I cannot directly visit the sign up page' do
      visit '/users/sign_up'
      expect(page).to_not have_content "Before you can make payment we need to set up your organisation's account."
      expect(page).to have_content 'Ready to jump in?'
    end

    context 'if I fail to configure two-factor authentication' do
      before do
        fill_in 'num_of_respondents', with: 300
        click_link 'Calculate'
        click_button 'Continue'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        click_button 'Send confirmation'
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        open_email(email)
        visit_in_email('Confirm my account')
        fill_in :otp_attempt, with: 'wrong otp'
        click_button 'Submit'
      end

      it 'lets me try again' do
        expect(page).to have_content 'The code you provided was invalid, please try again.'
        expect(page).to have_content 'Upgrade your security'
      end

      it 'does not let me start the assessment' do
        visit '/'
        click_link 'Start assessment'
        expect(page).to have_content 'Upgrade your security'
        expect(page).to have_content "You must finish setting up two-factor authentication before continuing."
      end
    end

    context 'by signing up' do
      let(:number_of_respondents) { 12 }

      before do
        fill_in 'num_of_respondents', with: number_of_respondents
        click_link 'Calculate'
        click_button 'Continue'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        click_button 'Send confirmation'
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        open_email(email)
        visit_in_email('Confirm my account')
        # Get the secret from the hidden input field. It's a bit sneaky but easier
        # than scanning the QR code...
        otp_secret = page.find('#otp_secret', visible: false).value
        totp = ROTP::TOTP.new(otp_secret)
        otp = totp.now
        fill_in :otp_attempt, with: otp
        click_button 'Submit'
      end

      context "User can make payment" do
        let!(:expected_price) {
          sprintf(
            '%.2f',
            PriceCalculator
              .cost(number_of_respondents)
              .fdiv(100)
          )
        }

        before do
          visit '/'
          click_link 'Sign in'
          fill_in 'user_email', with: email
          fill_in 'user_password', with: password
          click_button 'Sign in'
          visit new_payment_path
        end

        it 'accepts payment through stripe Checkout portal', js: true do
          expect(page).to have_css("#ProductSummary-totalAmount", text: "£#{expected_price}", wait: 15 )
          expect(page).to have_content(email)
          mock_stripe_checkout
          expect(page).to have_content('Thank you for your payment', wait: 10)
          expect(page).to have_content 'We want to display your results in a way that makes sense for your organisation.'
        end

        context 'after no paying and visiting the dashboard' do
          before do
            expect(page).to have_css("#ProductSummary-totalAmount", text: "£#{expected_price}", wait: 15 )
            expect(page).to have_content(email)
            # Click the cancel link. (I cannot add a helpfull id to the page
            # because it is the Stripe Checkout page.)
            click_on(class: 'Header-BusinessLink')
          end

          it 'accepts payment through stripe Checkout portal', js: true do
            expect(page).to have_content('To begin your assessment, we need to take payment.')
            click_button 'Make Payment'
            expect(page).to have_css("#ProductSummary-totalAmount", text: "£#{expected_price}", wait: 15 )
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 10)
            expect(page).to have_content 'We want to display your results in a way that makes sense for your organisation.'
          end
        end
      end

      context 'After users have made payment' do
        before { Assessment.last.update(paid_at: Time.now) }

        it 'the created assessment stores the number of respondents' do
          visit '/'
          click_link 'Sign in'
          fill_in 'user_email', with: email
          fill_in 'user_password', with: password
          click_button 'Sign in'
          click_link 'Start assessment'
          expect(page).to have_content 'We want to display your results in a way that makes sense for your organisation.'
          choose 'locations_no'
          choose 'departments_no'
          click_button 'Continue'
          element = page.find("#test-num-of-respondents")
          expect(element).to have_content number_of_respondents
        end

      end
    end

    context "if I fail to sign up properly" do
      let(:number_of_respondents) { 12 }

      before do
        fill_in 'num_of_respondents', with: number_of_respondents
        click_link 'Calculate'
        click_button 'Continue'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: 'Not the password'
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
        click_button 'Send confirmation'
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        expect(current_path).to eq confirm_email_path
      end
    end
  end

  context 'as a school' do
    before do
      visit '/'
      click_link 'School membership'
    end

    it 'works' do
      expect(page).to have_content "Membership for all educational settings is £#{Rails.configuration.fixed_school_price / 100} per setting annually."
      fill_in 'num_of_respondents', with: 25
      click_button 'Continue'
      expect(page).to have_content 'Great!'
      fill_in 'organisation_name', with: FFaker::Education.school
      fill_in 'user_email', with: email
      fill_in 'user_password', with: password
      fill_in 'user_password_confirmation', with: password
      click_button 'Send confirmation'
      expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
      expect(current_path).to eq confirm_email_path
    end

    context 'takes payment' do
      before do
        fill_in 'num_of_respondents', with: 25
        click_button 'Continue'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        click_button 'Send confirmation'
        User.last.update(confirmed_at: Time.now)
        visit '/'
        click_link 'Sign in'
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        click_button 'Sign in'
      end

      it 'accepts payment through stripe Checkout portal', js: true do
        visit new_payment_path
        expect(page).to have_css("#ProductSummary-totalAmount", text: "£#{Rails.configuration.fixed_school_price / 100}", wait: 15 )
        expect(page).to have_content(email)
        mock_stripe_checkout
        expect(page).to have_content('Thank you for your payment', wait: 15)
        expect(page).to have_content 'We want to display your results in a way that makes sense for your organisation.'
      end
    end
  end
end
