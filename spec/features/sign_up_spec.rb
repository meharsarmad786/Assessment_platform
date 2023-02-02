require 'rails_helper'
include ActionView::Helpers::NumberHelper

RSpec.describe 'Signup', type: :feature, js: true do
  let(:email) { FFaker::Internet.email }
  let(:password) { FFaker::Internet.password(15) }
  let(:organisation_name) { FFaker::Company.name }

  let!(:employee_survey) { FactoryBot.create(:survey, :employee) }
  let!(:rep_survey) { FactoryBot.create(:survey, :representative) }
  let!(:employee_active_survey) { ActiveSurvey.create(survey: employee_survey, respondent_type: employee_survey.respondent_type) }
  let!(:rep_active_survey) { ActiveSurvey.create(survey: rep_survey, respondent_type: rep_survey.respondent_type) }

  let(:mock_stripe_checkout) do
    Assessment.last.transition_to! :setting_up
    visit success_payments_path
  end

  context 'previewing costs' do
    before do
      visit '/'
      click_link 'Start Membership'
    end

    context 'selecting Staff Surveys only' do
      before do
        choose('Staff Only')
        expect(page).to have_content 'How much will GEC Membership be?'
      end

      it 'works for a state school' do
        fill_in 'num_of_respondents', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£450'
        fill_in 'num_of_respondents', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£450'
      end

      it 'works for a non-maintained/international school' do
        choose('A Non-Maintained/ International School')
        fill_in 'num_of_respondents', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£900'
        fill_in 'num_of_respondents', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£900'
      end

      it 'works for a multi academy trust/ LAs' do
        choose('Multi-academy trust (MAT)/ LAs')
        fill_in 'Number of settings', with: 2
        fill_in 'num_of_respondents', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£900'
        fill_in 'Number of settings', with: 3
        fill_in 'num_of_respondents', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£1350'
      end

      it "doesn't let me use a weak password" do
        weedy_password = 'thegec'

        visit '/users/sign_up?num_of_respondents=10&wants_student_surveys=false'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: weedy_password
        fill_in 'user_password_confirmation', with: weedy_password
        check('terms_and_privacy', allow_label_click: true)
        click_button 'Send confirmation'
        expect(page).to have_text 'Password not strong enough'
      end
    end

    context 'selecting Student and Staff Surveys' do
      before do
        choose('Staff & Students')
        expect(page).to have_content 'How much will GEC Membership be?'
      end

      it 'works for a state school' do
        fill_in 'num_of_respondents', with: 12
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£450'
        expect(page).to have_content '£350'
        expect(page).to have_content '£800'

        fill_in 'num_of_respondents', with: 120
        fill_in 'students_on_role', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£450'
        expect(page).to have_content '£350'
        expect(page).to have_content '£800'
      end

      it 'works for a non-maintained/international school' do
        choose('A Non-Maintained/ International School')
        fill_in 'num_of_respondents', with: 12
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£900'
        expect(page).to have_content '£350'
        expect(page).to have_content '£1250'

        fill_in 'num_of_respondents', with: 120
        fill_in 'students_on_role', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£900'
        expect(page).to have_content '£350'
        expect(page).to have_content '£1250'
      end

      it 'works for a multi academy trust/ LAs' do
        choose('Multi-academy trust (MAT)/ LAs')
        fill_in 'Number of settings', with: 2
        fill_in 'num_of_respondents', with: 12
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£900'
        expect(page).to have_content '£700'
        expect(page).to have_content '£1600'

        fill_in 'Number of settings', with: 3
        fill_in 'num_of_respondents', with: 120
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£1350'
        expect(page).to have_content '£1050'
        expect(page).to have_content '£2400'
      end

      it "doesn't let me use a weak password" do
        weedy_password = 'thegec'

        visit '/users/sign_up?num_of_respondents=10&wants_student_surveys=false'
        fill_in 'organisation_name', with: organisation_name
        fill_in 'user_email', with: email
        fill_in 'user_password', with: weedy_password
        fill_in 'user_password_confirmation', with: weedy_password
        check('terms_and_privacy', allow_label_click: true)
        click_button 'Send confirmation'
        expect(page).to have_text 'Password not strong enough'
      end
    end
  end

  context 'as a State/ Maintained School' do
    context 'with Staff Surveys only selected' do
      before do
        visit '/'
        click_link 'Start Membership'
        choose('Staff Only')
        fill_in 'num_of_respondents', with: 25
        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_text 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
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
            expect(page).to have_css('#ProductSummary-totalAmount', text: '£450', wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 15)
          end

          it 'takes me straight to the edit assessment page' do
            mock_stripe_checkout
            expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
          end
        end
      end
    end

    context 'with Staff and Student Surveys selected' do
      let(:number_of_trusts) { nil }
      let(:student_surveys_selected) { true }
      let(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'state_school', student_surveys_selected)
            .fdiv(100)
        )
      end

      before do
        visit '/'
        click_link 'Start Membership'
        choose('Staff & Students')
        fill_in 'num_of_respondents', with: 25
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_text 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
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
            expect(page).to have_css('#ProductSummary-totalAmount', text: expected_price, wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 15)
          end

          it 'takes me straight to the edit assessment page' do
            mock_stripe_checkout
            expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
          end
        end
      end
    end
  end

  context 'as a Multi Trust Academy school' do
    context 'with Staff Surveys only selected' do
      let!(:number_of_trusts) { 2 }
      let(:student_surveys_selected) { false }
      let!(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_selected)
            .fdiv(100)
        )
      end

      before do
        visit '/'
        click_link 'Start Membership'
        choose('Multi-academy trust (MAT)/ LAs')
        choose('Staff Only')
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
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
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
            expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_price}", wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 15)
          end

          context 'after payment' do
            before do
              visit new_payment_path
              expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_price}", wait: 15)
              expect(page).to have_content(email)
              mock_stripe_checkout
            end

            it 'takes me to edit assessment page' do
              expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
            end
          end
        end
      end
    end

    context 'with Staff & Student Surveys selected' do
      let!(:number_of_trusts) { 2 }
      let(:student_surveys_selected) { true }
      let!(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_selected)
            .fdiv(100)
        )
      end

      before do
        visit '/'
        click_link 'Start Membership'
        choose('Multi-academy trust (MAT)/ LAs')
        choose('Staff & Students')
        fill_in 'num_of_schools', with: number_of_trusts
        fill_in 'num_of_respondents', with: 2
        fill_in 'students_on_role', with: 12

        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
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
            expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 15)
          end

          context 'after payment' do
            before do
              visit new_payment_path
              expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
              expect(page).to have_content(email)
              mock_stripe_checkout
            end

            it 'takes me to edit assessment page' do
              expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
            end
          end
        end
      end
    end
  end

  context 'as an international school' do
    context 'with Staff Surveys only selected' do
      let!(:number_of_trusts) { 2 }
      let(:student_surveys_selected) { false }
      let!(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'non_maintained_school', student_surveys_selected)
            .fdiv(100)
        )
      end

      before do
        visit '/'
        click_link 'Start Membership'
        choose('A Non-Maintained/ International School')
        choose('Staff Only')
        fill_in 'num_of_schools', with: number_of_trusts
        fill_in 'num_of_respondents', with: 25
        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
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
            expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 15)
          end

          context 'after payment' do
            before do
              expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
              expect(page).to have_content(email)
              mock_stripe_checkout
            end

            it 'takes me to edit assessment page' do
              expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
            end
          end
        end
      end
    end

    context 'with Staff & Student Surveys selected' do
      let!(:number_of_trusts) { 2 }
      let(:student_surveys_selected) { true }
      let!(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'non_maintained_school', student_surveys_selected)
            .fdiv(100)
        )
      end

      before do
        visit '/'
        click_link 'Start Membership'
        choose('A Non-Maintained/ International School')
        choose('Staff & Students')
        fill_in 'num_of_schools', with: number_of_trusts
        fill_in 'num_of_respondents', with: 25
        fill_in 'students_on_role', with: 25
        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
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
            expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
            expect(page).to have_content(email)
            mock_stripe_checkout
            expect(page).to have_content('Thank you for your payment', wait: 15)
          end

          context 'after payment' do
            before do
              expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
              expect(page).to have_content(email)
              mock_stripe_checkout
            end

            it 'takes me to edit assessment page' do
              expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
            end
          end
        end
      end
    end
  end
end
