require 'rails_helper'

RSpec.describe 'When managing users', type: :feature do
  let!(:admin) { create :admin, :previously_signed_in }
  let!(:assessment) { FactoryBot.create :assessment }
  let!(:organisation) { assessment.organisation }
  let!(:owner) { organisation.owner }
  let!(:location) { FactoryBot.create :location, :with_representative, assessment: assessment }
  let!(:representative) { location.representative }

  before do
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

    it 'can access the organisation edit page' do
      visit(admins_organisations_path(q: organisation.name))

      first_table_row = page.all('tbody tr').first
      within first_table_row do
        click_button 'Actions'
        click_button 'Edit organisation'
      end

      expect(page).to have_current_path(edit_admins_organisation_path(organisation))
    end
  end

  context 'when visiting the organisation edit page' do
    it 'can update the organisation owner' do
      visit edit_admins_organisation_path(organisation)

      select(representative.email, from: 'organisation_owner_id')

      click_button 'Update'

      expect(page).to have_text('Organisation was successfully updated.')
    end

    it 'cannot add a user that already is a permitted viewer of a different organisation' do
      organisation_2 = create :organisation
      representative.update!(viewable_organisation: organisation_2)

      visit edit_admins_organisation_path(organisation)

      select(representative.email, from: 'organisation_owner_id')

      click_button 'Update'

      expect(page).to have_text('This user cannot become an owner of this organisation. Please contact Pixie Labs support.')
    end

    context 'when changing Wonde details' do
      it 'can update the organisation Wonde ID' do
        organisation.update!(wonde_id: 'A12345')

        visit edit_admins_organisation_path(organisation)

        expect(page).to have_field('organisation_wonde_id', with: 'A12345')

        fill_in 'organisation_wonde_id', with: 'B6789'
        click_button 'Update'

        expect(page).to have_text('Organisation was successfully updated.')
      end

      # TODO: Fix this test
      # Uncaught Error: Module build failed (from ./node_modules/@rails/webpacker/node_modules/babel-loader/lib/index.js):
      # Error: error:0308010C:digital envelope routines::unsupported
      xcontext 'when Wonde is enabled' do
        before do
          # organisation.update!(wonde_enabled: true, wonde_id: 'A12345')
          visit edit_admins_organisation_path(organisation)
        end

        it 'displays the postcode field', js: true do
          check 'organisation_wonde_enabled'

          expect(page).to have_field('organisation_postcode', readonly: true)
        end

        it 'displays the sync with wonde button' do
          expect(page).to have_button('Sync with Wonde')
        end
      end

      xit 'can display and update the organisation Wonde details', js: true do # Checkbox does not check
        visit edit_admins_organisation_path(organisation)

        expect(page).to have_field('organisation_postcode', visible: :hidden)

        find("label[for='organisation_wonde_enabled']").click

        fill_in 'organisation_wonde_id', with: 'B6789'
        click_button 'Update'

        expect(page).to have_text('Organisation was successfully updated.')
      end
    end
  end
end
