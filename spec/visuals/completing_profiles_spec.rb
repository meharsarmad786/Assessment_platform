require 'rails_helper'

RSpec.describe 'Completing profiles', :js, :visual, type: :feature do
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }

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
