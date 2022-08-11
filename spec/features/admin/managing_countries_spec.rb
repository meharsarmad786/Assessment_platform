require 'rails_helper'

RSpec.describe 'Managing countries', type: :feature, js: true do
  let!(:admin) { create(:admin, :previously_signed_in) }

  before { admin_sign_in_and_otp admin }

  it 'can create a country' do
    visit '/admin'
    click_link 'Countries'
    click_link 'New country'
    fill_in 'Name', with: 'Germany'
    fill_in 'Hidden demographics', with: 'Religion'
    click_button 'Save'
    expect(page).to have_text 'Country created'
    expect(page).to have_text 'Germany'
  end

  context 'with an existing country' do
    let!(:country) { create(:country) }

    it 'can edit it' do
      visit '/admin'
      click_link 'Countries'
      click_link 'Edit'
      fill_in 'Name', with: "#{country.name}_edited"
      fill_in 'Hidden demographics', with: 'sex'
      click_button 'Save'
      expect(page).to have_text 'Country updated'
      expect(page).to have_text "#{country.name}_edited"
      expect(page).to have_text 'sex'
    end

    it 'can delete it' do
      visit '/admin'
      click_link 'Countries'
      click_link 'Delete'
      page.accept_alert
      expect(page).to_not have_text country.name
      expect(page).to have_text 'Country deleted'
    end

    context 'that has associated data' do
      let!(:location) { create(:location, country: country) }

      it 'cannot be deleted' do
        visit '/admin'
        click_link 'Countries'
        click_link 'Delete'
        page.accept_alert
        expect(page).to have_text 'Cannot delete record'
        expect(page).to have_text country.name
      end
    end
  end
end
