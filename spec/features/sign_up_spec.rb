require 'rails_helper'
include ActionView::Helpers::NumberHelper

RSpec.describe 'Signup', type: :feature, js: true do
  let(:email) { FFaker::Internet.email }
  let(:password) { FFaker::Internet.password(15) }
  let(:organisation_name) { FFaker::Company.name }

  let(:employee_survey) { FactoryBot.create(:survey, :employee, :published) }
  let(:rep_survey) { FactoryBot.create(:survey, :representative, :published) }
  let(:student_survey) { FactoryBot.create(:survey, :student, :published) }

  let!(:employee_active_survey) { ActiveSurvey.create(survey: employee_survey, respondent_type: employee_survey.respondent_type) }
  let!(:rep_active_survey) { ActiveSurvey.create(survey: rep_survey, respondent_type: rep_survey.respondent_type) }
  let!(:student_active_survey) { ActiveSurvey.create(survey: student_survey, respondent_type: student_survey.respondent_type) }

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
        expect(page).to have_content '£1000'
        fill_in 'num_of_respondents', with: 120
        click_link 'Calculate'
        expect(page).to have_content "£#{PriceCalculator::SCHOOL_COST / 100}"
      end

      it 'works for a non-maintained/international school' do
        choose('Individual non-maintained/ international school')
        fill_in 'num_of_respondents', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£2000'
        fill_in 'num_of_respondents', with: 120
        click_link 'Calculate'
        expect(page).to have_content "£#{PriceCalculator::NON_MAINTAINED_SCHOOL_COST / 100}"
      end

      it 'works for a multi academy trust/ LAs' do
        choose('School cluster/ Multi-Academy Trust/ LA/ region/ group')
        fill_in 'Number of settings', with: 2
        fill_in 'num_of_respondents', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£2000'
        fill_in 'Number of settings', with: 3
        fill_in 'num_of_respondents', with: 120
        click_link 'Calculate'
        expect(page).to have_content "£#{PriceCalculator::SCHOOL_COST * 3 / 100}"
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
        expect(page).to have_content '£1000'
        expect(page).to have_content '£12'
        expect(page).to have_content '£1012'

        fill_in 'num_of_respondents', with: 120
        fill_in 'students_on_role', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£1000'
        expect(page).to have_content '£120'
        expect(page).to have_content "£#{(PriceCalculator::SCHOOL_COST / 100) + (PriceCalculator::PER_STUDENT_COST * 120 / 100)}"
      end

      it 'works for a non-maintained/international school' do
        choose('Individual non-maintained/ international school')
        fill_in 'num_of_respondents', with: 12
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£2000'
        expect(page).to have_content '£24'
        expect(page).to have_content '£2024'

        fill_in 'num_of_respondents', with: 120
        fill_in 'students_on_role', with: 120
        click_link 'Calculate'
        expect(page).to have_content '£2000'
        expect(page).to have_content '£240'
        expect(page).to have_content "£#{(PriceCalculator::NON_MAINTAINED_SCHOOL_COST / 100) + (PriceCalculator::NON_MAINTAINED_PER_STUDENT_COST * 120 / 100)}"
      end

      it 'works for a multi academy trust/ LAs' do
        choose('School cluster/ Multi-Academy Trust/ LA/ region/ group')
        fill_in 'Number of settings', with: 2
        fill_in 'num_of_respondents', with: 12
        fill_in 'students_on_role', with: 12
        click_link 'Calculate'
        expect(page).to have_content '£2000'
        expect(page).to have_content '£12'
        expect(page).to have_content '£2012'

        number_of_settings = 3
        number_of_staff = 120
        number_of_students = 120
        settings_cost = PriceCalculator::SCHOOL_COST * number_of_settings / 100
        staff_cost = PriceCalculator::PER_STUDENT_COST * number_of_staff / 100
        student_cost = PriceCalculator::PER_STUDENT_COST * number_of_students / 100

        fill_in 'Number of settings', with: number_of_settings
        fill_in 'num_of_respondents', with: number_of_staff
        fill_in 'students_on_role', with: number_of_students
        click_link 'Calculate'
        expect(page).to have_content "£#{settings_cost}"
        expect(page).to have_content "£#{staff_cost}"
        expect(page).to have_content "£#{settings_cost + student_cost}"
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
    # These tests are very chunky, I'll remove the with "Staff Surveys Only"
    # And test it for another organisation type
    context 'with Staff Surveys only selected' do
      it 'setting up and payment journey is smooth' do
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

        # There is no AssessmentSurvey with student respondent type created
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        expect(current_path).to eq confirm_email_path
        open_email(email)
        visit_in_email 'Confirm my account'
        expect(page).to have_content('Upgrade your security')
        setup_otp
        # The comma thousands separator here is unique to this payment page.
        # It's not replicated anywhere else as far as I know.
        expect(page).to have_css('#ProductSummary-totalAmount', text: '£1,000.00', wait: 15)
        expect(page).to have_content(email)
        mock_stripe_checkout
        expect(page).to have_content('Thank you for your payment', wait: 15)
        expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
      end
    end
  end

  context 'as a Multi Trust Academy school' do
    context 'with Staff & Student Surveys selected' do
      let!(:number_of_trusts) { 2 }
      let(:student_surveys_selected) { true }
      let!(:number_of_students) { 120 }

      let!(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'multi_academy_trust', student_surveys_selected, number_of_students)
            .fdiv(100)
        )
      end

      it 'payment journey is smooth' do
        visit '/'
        click_link 'Start Membership'
        choose('School cluster/ Multi-Academy Trust/ LA/ region/ group')
        choose('Staff & Students')
        fill_in 'num_of_schools', with: number_of_trusts
        fill_in 'num_of_respondents', with: 2
        fill_in 'students_on_role', with: number_of_students

        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        expect(current_path).to eq confirm_email_path
        open_email(email)
        visit_in_email 'Confirm my account'
        expect(page).to have_content('Upgrade your security')
        setup_otp
        expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
        expect(page).to have_content(email)
        mock_stripe_checkout
        expect(page).to have_content('Thank you for your payment', wait: 15)
        expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
      end
    end
  end

  context 'as an international school' do
    # These tests are very chunky, I'll remove the with "Staff Surveys Only"
    # And test it for another organisation type
    context 'with Staff & Student Surveys selected' do
      let!(:number_of_trusts) { 2 }
      let!(:number_of_students) { 120 }
      let(:student_surveys_selected) { true }

      let!(:expected_price) do
        format(
          '%.2f',
          PriceCalculator
            .total_cost(number_of_trusts, 'non_maintained_school', student_surveys_selected, number_of_students)
            .fdiv(100)
        )
      end

      it 'payment journey is smooth' do
        visit '/'
        click_link 'Start Membership'
        choose('Individual non-maintained/ international school')
        choose('Staff & Students')
        fill_in 'num_of_schools', with: number_of_trusts
        fill_in 'num_of_respondents', with: 25
        fill_in 'students_on_role', with: number_of_students
        click_link 'Calculate'
        click_button 'Continue'
        expect(page).to have_content 'Great!'
        fill_in 'organisation_name', with: FFaker::Education.school
        fill_in 'user_email', with: email
        fill_in 'user_password', with: password
        fill_in 'user_password_confirmation', with: password
        check('terms_and_privacy', allow_label_click: true)
        expect { click_button 'Send confirmation' }.to change { AssessmentSurvey.count }.from(0).to(ActiveSurvey.count)
        expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
        expect(current_path).to eq confirm_email_path
        open_email(email)
        visit_in_email 'Confirm my account'
        expect(page).to have_content('Upgrade your security')
        setup_otp
        expect(page).to have_css('#ProductSummary-totalAmount', text: number_to_currency(expected_price, unit: '£').to_s, wait: 15)
        expect(page).to have_content(email)
        mock_stripe_checkout
        expect(page).to have_content('Thank you for your payment', wait: 15)
        expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
      end
    end
  end
end
