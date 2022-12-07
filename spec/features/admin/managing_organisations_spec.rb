require 'rails_helper'

RSpec.describe 'When managing users', type: :feature, js: true do
  let!(:admin) { create :admin, :previously_signed_in }
  let!(:assessment) { FactoryBot.create :assessment }
  let!(:organisation) { assessment.organisation }
  let!(:owner) { organisation.owner }
  let!(:location) { FactoryBot.create :location, :with_representative, assessment: assessment }
  let!(:representative) { location.representative }

  before do
    organisation.update!(organisation_type: 'school')
    admin_sign_in_and_otp admin
  end

  context 'when visiting the organisation index' do
    it 'displays the organisation details' do
      visit(admins_organisations_path(q: organisation.name))

      first_table_row = page.all('tbody tr').first

      expect(first_table_row).to have_text(organisation.name)
      expect(first_table_row).to have_text(organisation.owner.email)
      expect(first_table_row).to have_text('School')
      expect(first_table_row).to have_text('1')
    end

    it 'can update the organisation owner' do
      visit(admins_organisations_path(q: organisation.name))

      first_table_row = page.all('tbody tr').first
      within first_table_row do
        click_button 'Actions'
        click_button 'Edit organisation'
      end

      select(representative.email, from: 'organisation_owner_id')

      accept_confirm do
        click_button 'Update'
      end

      expect(page).to have_text('Organisation was successfully updated.')
    end

    it 'cannot add a user that already is a permitted viewer of a different organisation' do
      organisation_2 = create :organisation
      representative.update!(viewable_organisation: organisation_2)

      visit(admins_organisations_path(q: organisation.name))

      first_table_row = page.all('tbody tr').first
      within first_table_row do
        click_button 'Actions'
        click_button 'Edit organisation'
      end

      select(representative.email, from: 'organisation_owner_id')

      accept_confirm do
        click_button 'Update'
      end

      expect(page).to have_text('This user cannot become an owner of this organisation. Please contact Pixie Labs support.')
    end
  end
end
