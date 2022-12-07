require 'rails_helper'

RSpec.describe 'Completing the organisation profile', type: :feature do
  # Fields common across business and education orgs.
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }
  let!(:country) { create :country }

  context 'signed in as a business owner' do
    let(:assessment) { create :assessment, :self_assessment_launched }
    let(:organisation) { assessment.organisation, :school }
    let(:industry) { Industry.names.sample }

    before do
      sign_in_and_otp organisation.owner
      visit '/'
    end

    it 'can see a widget telling you to complete the organisation profile on the dashboard' do
      expect(page).to have_link 'Complete profile'
    end

    it 'can submit my organisation information' do
      click_link 'Complete profile'
      select country.name
      select industry, from: 'organisation_industry'
      fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
      fill_in 'organisation[reason_for_signup]', with: reason_for_signup
      check 'assessment_female_led'
      click_button 'Confirm'
      expect(page).to have_content 'Profile complete'
      expect(page).to_not have_link 'Complete profile'
    end

    context "if the user doesn't complete the form" do
      scenario 'the widget is still on the dashboard' do
        click_link 'Complete profile'
        click_button 'Confirm'
        expect(page).to have_content "Industry can't be blank"
        visit '/'
        expect(page).to have_link 'Complete profile'
      end
    end

    context 'if my assessment has locations' do
      let!(:location) { create :location, assessment: assessment }

      it 'does not ask me to choose a country for my organisation' do
        click_link 'Complete profile'
        expect(page).to have_text "Let's begin with some information"
        expect(page).to_not have_select 'assessment_country_id'
      end
    end
  end

  context 'signed in as a school admin' do
    let(:organisation) { create :organisation, :school }
    let!(:assessment) { create :assessment, :self_assessment_launched, organisation: organisation }
    let(:educational_setting_type) { EducationalSettingType.names.sample }

    before do
      sign_in_and_otp organisation.owner
      visit '/'
    end

    it 'can see a widget telling you to complete the organisation profile on the dashboard' do
      expect(page).to have_link 'Complete profile'
    end

    it 'can submit my school information' do
      click_link 'Complete profile'
      select country.name

      fill_in 'organisation_urn', with: '111111'
      select educational_setting_type, from: 'organisation_educational_setting_type'
      fill_in 'organisation_website', with: FFaker::Internet.http_url
      fill_in 'organisation_cluster_chain_or_mat', with: 'No'
      check 'organisation_owner_is_senior'
      fill_in 'organisation_represented_organisation', with: FFaker::Company.name
      choose 'organisation_student_body_makeup_mixed_sex'
      fill_in 'organisation[reason_for_signup]', with: reason_for_signup

      fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
      fill_in 'assessment_age_phase', with: 'Key Stage 4'
      fill_in 'assessment_students_on_role', with: rand(1000)
      fill_in 'assessment_full_time_staff', with: rand(1000)
      fill_in 'assessment_part_time_staff', with: rand(1000)
      fill_in 'assessment_focusing_on_whole_setting', with: 'Yes'

      click_button 'Confirm'
      expect(page).to have_content 'Profile complete'
      expect(page).to_not have_link 'Complete profile'
    end

    context "if the user doesn't complete the form" do
      scenario 'the widget is still on the dashboard' do
        click_link 'Complete profile'
        click_button 'Confirm'
        expect(page).to have_content "Reason for signup can't be blank"
        expect(page).to have_content 'GEC Champion: Please accept responsibility for GEC commitments'
        visit '/'
        expect(page).to have_link 'Complete profile'
      end
    end

    context 'if my assessment has locations' do
      let!(:location) { create :location, assessment: assessment }

      it 'does not ask me to choose a country for my organisation' do
        click_link 'Complete profile'
        expect(page).to have_text "Let's begin with some information"
        expect(page).to_not have_select 'assessment_country_id'
      end
    end
  end
end
