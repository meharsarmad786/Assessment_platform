require 'rails_helper'

RSpec.describe 'Completing the organisation profile', type: :feature do
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }

  context 'signed in as a business owner' do
    let(:assessment) { create :assessment, :paid }
    let(:organisation) { assessment.organisation }
    let(:industry) { Industry.names.sample }

    before do
      sign_in organisation.owner
    end

    context 'with a launched assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        visit '/'
      end

      it 'can see a widget telling you to complete the organisation profile on the dashboard' do
        expect(page).to have_link 'Complete profile'
      end

      it 'can submit my organisation information' do
        click_link 'Complete profile'
        select industry, from: 'organisation_industry'
        fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
        fill_in 'organisation[reason_for_signup]', with: reason_for_signup
        choose 'assessment_female_led_false'
        choose 'assessment_equal_leadership_false'
        choose 'assessment_equal_management_false'
        click_button 'Confirm'
        expect(page).to have_content 'Profile complete'
        expect(page).to_not have_link 'Complete profile'
      end

      context "if the user doesn't complete the form" do
        scenario 'the widget is still on the dashboard' do
          click_link 'Complete profile'
          click_button 'Confirm'
          expect(page).to have_content "Industry can't be blank"
          visit "/"
          expect(page).to have_link 'Complete profile'
        end
      end
    end
  end

  context 'signed in as a school admin' do
    let(:organisation) { create :organisation, :school }
    let!(:assessment) { create :assessment, :self_assessment_launched, :paid, organisation: organisation }
    let(:educational_setting_type) { EducationalSettingType.names.sample }

    before do
      sign_in organisation.owner
      visit "/"
    end

    it 'can see a widget telling you to complete the organisation profile on the dashboard' do
      expect(page).to have_link 'Complete profile'
    end

    it 'can submit my school information' do
      click_link 'Complete profile'
      fill_in 'organisation_urn', with: '111111'
      select educational_setting_type, from: 'organisation_educational_setting_type'
      fill_in 'organisation_website', with: FFaker::Internet.http_url
      fill_in 'organisation_cluster_chain_or_mat', with: 'No'
      choose 'organisation_student_body_makeup_mixed_sex'
      fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
      fill_in 'organisation[reason_for_signup]', with: reason_for_signup
      choose 'assessment_equal_leadership_false'
      click_button 'Confirm'
      expect(page).to have_content 'Profile complete'
      expect(page).to_not have_link 'Complete profile'
    end

    context "if the user doesn't complete the form" do
      scenario 'the widget is still on the dashboard' do
        click_link 'Complete profile'
        click_button 'Confirm'
        expect(page).to have_content "Reason for signup can't be blank"
        visit "/"
        expect(page).to have_link 'Complete profile'
      end
    end

  end
end
