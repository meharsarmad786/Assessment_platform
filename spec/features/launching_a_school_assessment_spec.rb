require 'rails_helper'

RSpec.feature 'Launching a school assessment', type: :feature do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation, :school, owner: user }
  let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }

  context 'as a confirmed user' do
    before do
      sign_in_and_otp user
      visit '/'
      click_link 'Start assessment'
    end

    # Perhaps we can have a separate context for MATs here

    it 'shows correct steps' do
      expect(page).to have_content 'Custom filters'
      expect(page).to have_content 'Custom groups'
      expect(page).to_not have_content 'Custom locations'
      expect(page).to_not have_content 'Add representatives'
      expect(page).to have_content 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
    end

    it 'works' do
      click_link 'Confirm'
      expect(page).to have_content 'Setting Self Assessment'
      expect(page).to have_link 'Complete profile'
      expect(page).to have_link 'Complete Self Assessment'
    end
  end
end
