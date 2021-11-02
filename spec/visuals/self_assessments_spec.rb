require 'rails_helper'

RSpec.describe 'Self assessments', :js, :visual, type: :feature do
  let(:user) { FactoryBot.create :user, :confirmed }

  context 'for a school' do
    let(:organisation) { FactoryBot.create :organisation, :school, :complete_with_info, owner: user }
    let!(:section) { FactoryBot.create(:section, :school_representative, :with_questions, number: 1, survey: assessment.representative_survey) }
    let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, organisation: organisation }

    it 'renders' do
      sign_in_and_otp user
      visit '/'
      click_link 'Complete Self Assessment'
      expect(page).to have_content section.questions.first.title
      page.percy_snapshot page, name: 'A school self assessment section'
    end
  end

  context 'for a business' do
    let(:organisation) { FactoryBot.create :organisation, :complete_with_info, owner: user }
    let!(:section) { FactoryBot.create(:section, :business_representative, :with_questions, number: 1, survey: assessment.representative_survey) }
    let!(:section_2) { FactoryBot.create(:section, :business_representative, :with_questions, number: 2, survey: assessment.representative_survey) }
    let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, organisation: organisation }

    it 'renders' do
      sign_in_and_otp user
      visit '/'
      click_link 'Complete Self Assessment'
      expect(page).to have_content section.questions.first.title
      page.percy_snapshot page, name: 'An organisation self assessment section'
    end
  end
end
