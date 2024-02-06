require 'rails_helper'
include ActionView::Helpers::NumberHelper

RSpec.describe 'Renewing an asessment', type: :feature, js: true do
  let(:employee_survey) { FactoryBot.create(:survey, :employee, :published) }
  let(:rep_survey) { FactoryBot.create(:survey, :representative, :published) }
  let(:student_survey) { FactoryBot.create(:survey, :student, :published) }

  let!(:employee_active_survey) { ActiveSurvey.create(survey: employee_survey, respondent_type: employee_survey.respondent_type) }
  let!(:rep_active_survey) { ActiveSurvey.create(survey: rep_survey, respondent_type: rep_survey.respondent_type) }
  let!(:student_active_survey) { ActiveSurvey.create(survey: student_survey, respondent_type: student_survey.respondent_type) }

  let!(:user) { create(:user, :confirmed) }
  let!(:organisation) { create(:organisation, membership_active_until: 1.day.ago, owner: user, student_surveys_enabled_at: Time.now) }
  let!(:assessment) { create(:assessment, :employee_assessment_launched, organisation: organisation, students_on_role: students_on_role) }

  let(:students_on_role) { 40 }

  let(:mock_stripe_checkout) do
    Assessment.last.transition_to! :setting_up
    visit success_payments_path
  end

  context 'Renewing assessment' do
    context 'Organisation previously had students' do
      context 'selecting Staff Surveys only' do
        it 'works for a state school' do
          sign_in_and_otp user
          visit '/'
          click_link 'Let’s go!'
          choose('Staff Only')
          fill_in 'num_of_respondents', with: 12
          click_link 'Calculate'
          click_button 'Continue'
          expect(page).to have_current_path(new_payment_path)
          mock_stripe_checkout
          expect(page).to have_content('Thank you for your payment', wait: 15)
        end
      end
    end
  end
end
