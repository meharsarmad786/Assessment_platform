require 'rails_helper'

RSpec.feature "Launching a school assessment", type: :feature do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation, :school,  owner: user}
  let!(:assessment) { FactoryBot.create :assessment, :paid, organisation: organisation}

  context 'as a confirmed user' do
    before do
      sign_in user
      visit '/'
      click_link 'Start assessment'
    end

    it 'skips adding custom filters' do
      expect(page).to_not have_content 'Custom filters'
      expect(page).to_not have_content 'Custom locations'
      expect(page).to_not have_content 'Custom departments'
      expect(page).to_not have_content 'Add representatives'
      expect(page).to have_content 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
    end

    it 'works' do
      click_link 'Launch self assessment'
      expect(page).to have_content 'Organisation Self-Assessment'
      expect(page).to have_link 'Complete profile'
      expect(page).to have_link 'Complete self-assessment'
    end
  end
end
