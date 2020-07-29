require 'rails_helper'

RSpec.describe 'Completing the organisation profile', type: :feature do
  let(:assessment) { create :assessment }
  let(:organisation) { assessment.organisation }
  let(:organisation_name) { FFaker::Company.name }
  let(:industry) { Industry.names.sample }
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }

  context 'signed in as an organisation owner' do
    before do
      sign_in organisation.owner
    end

    context 'with a launched assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        visit '/'
      end

      it 'can see a widget telling you to complete the organisation profile on the dashboard' do
        expect(page).to have_link 'Complete your profile'
      end

      it 'can submit my organisation information' do
        click_link 'Complete your profile'
        fill_in 'organisation[name]', with: organisation_name
        select industry, from: 'organisation_industry'
        fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
        fill_in 'organisation[reason_for_signup]', with: reason_for_signup
        choose 'assessment_female_led_true'
        choose 'assessment_equal_leadership_true'
        choose 'assessment_equal_management_true'
        click_button 'Confirm'
        expect(page).to have_content 'Profile complete'
        expect(page).to_not have_link 'Complete your profile'
      end

      context "if the user doesn't complete the form" do
        scenario 'the widget is still on the dashboard' do
          click_link 'Complete your profile'
          click_button 'Confirm'
          expect(page).to have_content "Name can't be blank"
          visit "/"
          expect(page).to have_link 'Complete your profile'
        end
      end
    end
  end
end
