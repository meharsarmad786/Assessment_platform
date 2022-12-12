require 'rails_helper'

RSpec.describe 'Signup', type: :feature do
  let(:email) { FFaker::Internet.email }
  let(:password) { FFaker::Internet.password(15) }
  let(:organisation_name) { FFaker::Company.name }

  let!(:employee_school_survey) { FactoryBot.create(:survey, :school, :employee) }
  let!(:rep_school_survey) { FactoryBot.create(:survey, :school, :representative) }
  let!(:employee_school_active_survey) { ActiveSurvey.create(survey: employee_school_survey, organisation_type: employee_school_survey.organisation_type, respondent_type: employee_school_survey.respondent_type) }
  let!(:rep_school_active_survey) { ActiveSurvey.create(survey: rep_school_survey, organisation_type: rep_school_survey.organisation_type, respondent_type: rep_school_survey.respondent_type) }

  let(:mock_stripe_checkout) do
    Assessment.last.transition_to! :setting_up
    visit success_payments_path
  end

  before do
    create :survey, :employee, :school
    create :survey, :representative, :school
  end

  context 'previewing costs', js: true do
    before do
      visit '/'
      click_link 'Education membership'
    end

    it 'works for a state school' do
      expect(page).to have_content 'How much will GEC Membership be?'
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '£450'
      fill_in 'num_of_respondents', with: 120
      click_link 'Calculate'
      expect(page).to have_content '£450'
    end

    it 'works for a non-maintained/international school' do
      expect(page).to have_content 'How much will GEC Membership be?'
      page.choose('A Non-Maintained/ International School')
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '£900'
      fill_in 'num_of_respondents', with: 120
      click_link 'Calculate'
      expect(page).to have_content '£900'
    end

    it 'works for a multi academy trust/ LAs' do
      expect(page).to have_content 'How much will GEC Membership be?'
      page.choose('Multi-academy trust (MAT)/ LAs')
      fill_in 'Number of settings', with: 2
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '£900'
      fill_in 'Number of settings', with: 3
      fill_in 'num_of_respondents', with: 120
      click_link 'Calculate'
      expect(page).to have_content '£1350'
    end
  end

  context 'previewing costs', js: true do
    before do
      visit '/'
      click_link 'Education membership'
    end

    it 'works for a state school' do
      expect(page).to have_content 'How much will GEC Membership be?'
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '£450'
      fill_in 'num_of_respondents', with: 120
      click_link 'Calculate'
      expect(page).to have_content '£450'
    end

    it 'works for a non-maintained/international school' do
      expect(page).to have_content 'How much will GEC Membership be?'
      page.choose('A Non-Maintained/ International School')
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '£900'
      fill_in 'num_of_respondents', with: 120
      click_link 'Calculate'
      expect(page).to have_content '£900'
    end

    it 'works for a multi academy trust/ LAs' do
      expect(page).to have_content 'How much will GEC Membership be?'
      page.choose('Multi-academy trust (MAT)/ LAs')
      fill_in 'Number of settings', with: 2
      fill_in 'num_of_respondents', with: 12
      click_link 'Calculate'
      expect(page).to have_content '£900'
      fill_in 'Number of settings', with: 3
      fill_in 'num_of_respondents', with: 120
      click_link 'Calculate'
      expect(page).to have_content '£1350'
    end
  end

  it 'I cannot directly visit the sign up page' do
    visit '/users/sign_up'
    expect(page).to_not have_content "Before you can make payment we need to set up your organisation's account."
    expect(page).to have_content 'Ready to jump in?'
  end

  it "doesn't let me use a weak password" do
    weedy_password = 'thegec'

    visit '/users/sign_up?num_of_respondents=10&organisation_type=school'
    fill_in 'organisation_name', with: organisation_name
    fill_in 'user_email', with: email
    fill_in 'user_password', with: weedy_password
    fill_in 'user_password_confirmation', with: weedy_password
    check('terms_and_privacy', allow_label_click: true)
    click_button 'Send confirmation'
    expect(page).to have_text 'Password not strong enough'
  end

  context 'as a school', js: true do
    before do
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

  context 'as a Multi Trust Academy school', js: true do
    let!(:number_of_trusts) { 2 }
    let!(:expected_price) do
      format(
        '%.2f',
        PriceCalculator
          .cost(number_of_trusts, 'multi_academy_trust')
          .fdiv(100)
      )
    end
    before do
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

  context 'as an international school', js: true do
    let!(:number_of_trusts) { 2 }
    let!(:expected_price) do
      format(
        '%.2f',
        PriceCalculator
          .cost(number_of_trusts, 'non_maintained_school')
          .fdiv(100)
      )
    end

    before do
      visit '/'
      click_link 'Education membership'
      choose('A Non-Maintained/ International School')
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
          expect(page).to have_css('#ProductSummary-totalAmount', text: "£#{expected_price}", wait: 15)
          expect(page).to have_content(email)
          mock_stripe_checkout
          expect(page).to have_content('Thank you for your payment', wait: 15)
        end

        context 'after payment' do
          before do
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
end
