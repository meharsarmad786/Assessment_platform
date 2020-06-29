require 'rails_helper'

# TODO: This may need joining up with other tests we have around filling out a
# self-assessment
RSpec.describe 'Filling out a self-assessment', type: :feature do

  context 'as an organisation owner' do
    let(:user) { FactoryBot.create :user, :confirmed }
    # We need a section, with questions, too
    let!(:section) { FactoryBot.create :section, :representative, :with_questions }
    
    before do
      sign_in user
    end

    it 'lets me submit organisation information' do
      organisation_name = FFaker::Company.name
      industry = Industry.names.sample
      gender_pay_gap = 0
      reason_for_signup = FFaker::Company.catch_phrase

      visit '/self_assessments/new'
      fill_in 'organisation[name]', with: organisation_name
      # This'll be picking from a dropdown eventually
      select industry, from: 'organisation_industry'
      fill_in 'self_assessment[gender_pay_gap]', with: gender_pay_gap
      fill_in 'organisation[reason_for_signup]', with: reason_for_signup
      choose 'self_assessment_female_led_yes'
      choose 'self_assessment_equal_leadership_yes'
      choose 'self_assessment_equal_management_yes'

      click_button 'Next'

      expect(page).to have_content section.title
    end
  end

end