require 'rails_helper'

RSpec.feature 'Launching a school assessment', type: :feature, js: true do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation, :school, owner: user, school_type: 'multi_academy_trust', has_locations: true }
  let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }
  let!(:country) { create :country }

  context 'as a confirmed user' do
    before do
      sign_in_and_otp user
      visit '/'
      click_link 'Start assessment'
    end

    #  TODO tests for adding a location
    # TODO tests for adding a champion
    
    it 'shows correct steps' do
      expect(page).to have_content 'Custom Filters'
      expect(page).to have_content 'Add Settings'
      expect(page).to have_content 'Add Groups'
      expect(page).to have_content 'Add Champions'
      expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
      expect(page).to have_button 'Continue'
    end

    context 'when school does not have groups' do
      it 'starts an assessment' do
        expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
        expect(page).to have_content 'Do you have different groups that you\'d like to be able to view separately?'
        click_button 'Continue'
        expect(page).to have_content 'Let\'s add the different settings that you\'d like to be able to view separately in your results.'
        fill_in placeholder: 'e.g. Setting name', with: 'School 1'
        select country.name
        click_button 'Continue'
        expect(page).to have_content 'Now let\'s think about completing the Self Assessment'
        expect(page).to have_content 'You can invite champions to complete a Self Assessment for each of your settings. You\'ll be able to see all their answers.'
        fill_in placeholder: 'Name', with: 'ABCD'
        fill_in placeholder: 'Email', with: 'absc@mail.com'
        click_button 'Final check'
        expect(page).to have_content 'Settings'
        expect(page).to have_content 'Champions'
        expect(page).to have_content 'absc@mail.com'
        expect(page).to have_link 'Confirm'
      end

      context 'when school has groups' do
        it 'starts an assessment' do
          expect(page).to have_content 'We want to display your results in a way that makes sense for your setting.'
          expect(page).to have_content 'Do you have different groups that you\'d like to be able to view separately?'
          page.find('.switch').click
          click_button 'Continue'
          expect(page).to have_content 'Let\'s add the different settings that you\'d like to be able to view separately in your results.'
          fill_in placeholder: 'e.g. Setting name', with: 'School 1'
          select country.name
          click_button 'Continue'
          expect(page).to have_content 'First let\'s add the different groups that you\'d like to be able to view separately in your results.'
          fill_in placeholder: 'e.g. Marketing', with: 'Marketing'
          click_button 'Continue'
          expect(page).to have_content 'Now let\'s think about completing the Self Assessment'
          expect(page).to have_content 'You can invite champions to complete a Self Assessment for each of your settings. You\'ll be able to see all their answers.'
          fill_in placeholder: 'Name', with: 'ABCD'
          fill_in placeholder: 'Email', with: 'absc@mail.com'
          click_button 'Final check'
          expect(page).to have_content 'Settings'
          expect(page).to have_content 'Champions'
          expect(page).to have_content 'absc@mail.com'
          expect(page).to have_link 'Confirm'
        end
      end
    end
  end
end
