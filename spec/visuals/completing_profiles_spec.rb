require 'rails_helper'

RSpec.describe 'Completing profiles', :js, :visual, type: :feature do
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }

  context 'as a business owner' do
    let(:assessment) { create :assessment, :self_assessment_launched }
    let(:organisation) { assessment.organisation }
    let(:industry) { Industry.names.last }

    scenario 'Completing an organisation profile' do
      sign_in_and_otp organisation.owner
      visit '/'
      click_link 'Complete profile'
      select industry, from: 'organisation_industry'
      page.percy_snapshot page, name: RSpec.current_example.description
    end
  end

  context 'as a school admin' do
    let(:organisation) { create :organisation, :school }
    let!(:assessment) { create :assessment, :self_assessment_launched, organisation: organisation }
    let(:educational_setting_type) { EducationalSettingType.names.sample }

    scenario 'Completing a school profile' do
      sign_in_and_otp organisation.owner
      visit '/'
      click_link 'Complete profile'
      fill_in 'organisation_urn', with: '111111'
      page.percy_snapshot page, name: 'Completing a school profile'
    end
  end
end
