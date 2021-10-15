require 'rails_helper'

RSpec.describe 'Resources', :js, :visual, type: :feature do
  let(:dashboard_business_resource_title) { 'TEST Dashboard - Business resource' }
  let(:not_dashboard_business_resource_title) { 'TEST Not dashboard - Business resource' }
  let(:dashboard_education_resource_title) { 'TEST Dashboard - Education resource' }
  let(:not_dashboard_education_resource_title) { 'TEST Not dashboard - Education resource' }
  let(:organisation) { create :organisation, :complete_with_info }
  let!(:assessment) { create :assessment, :self_assessment_launched, organisation: organisation }

  context 'for a school' do
    before do
      assessment.organisation.update!(organisation_type: :school)
    end

    scenario 'is visually consistent' do
      sign_in_and_otp assessment.organisation.owner
      visit '/resources'
      expect(page).to have_content 'GEC Library'
      page.percy_snapshot page, name: 'Education resources hub'
      resource_link = all("##{dashboard_education_resource_title.parameterize}").first
      resource_link.click
      expect(page).to have_text 'This is the intro copy', wait: 15
      page.percy_snapshot page, name: 'Education single resource'
    end
  end

  context 'for a business' do
    scenario 'is visually consistent' do
      sign_in_and_otp assessment.organisation.owner
      visit '/resources'
      expect(page).to have_content 'GEC Library'
      page.percy_snapshot page, name: 'Business resources hub'
      resource_link = all("##{dashboard_business_resource_title.parameterize}").first
      resource_link.click
      expect(page).to have_content 'Assess and Address', wait: 15
      page.percy_snapshot page, name: 'Single business resource'
    end
  end
end
