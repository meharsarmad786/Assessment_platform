require 'rails_helper'

RSpec.describe 'When managing users', type: :feature, js: true do
  let!(:admin) { create :admin, :previously_signed_in }
  let!(:user_1) { create :user, :representative, created_at: 1.day.ago }
  let!(:user_2) { create :user, :confirmed, created_at: 2.days.ago }
  before { admin_sign_in_and_otp admin }

  context 'if a user needs their 2FA reset' do
    context 'assuming the update succeeds' do
      it 'an admin can reset the 2FA' do
        visit admins_users_path(q: user_1.email)
        click_button 'Actions'
        accept_confirm do
          click_button 'Reset 2FA'
        end
        expect(page).to have_content "You've reset #{user_1.email}'s 2FA."
        expect(user_1.reload.last_otp_at).to be nil
      end

      it 'the email search is preserved' do
        visit admins_users_path(q: user_1.email)
        expect(page).not_to have_content user_2.email
        click_button 'Actions'
        accept_confirm do
          click_button 'Reset 2FA'
        end
        first_table_row = page.all('tbody tr').first
        expect(first_table_row).to have_content user_1.email
        expect(page).not_to have_content user_2.email
      end
    end

    context 'if the update goes wrong' do
      before do
        allow_any_instance_of(User).to receive(:update).and_return(false)
      end

      it 'an admin is shown a message telling them something went wrong' do
        visit admins_users_path

        first_table_row = page.all('tbody tr').first
        within first_table_row do
          click_button 'Actions'
        end
        accept_confirm do
          click_button 'Reset 2FA'
        end
        expect(page).to have_content 'Something went wrong. Please contact Pixie Labs. These are the errors:'
        expect(user_1.reload.last_otp_at).not_to be nil
      end

      it 'the email search is preserved' do
        visit admins_users_path(q: user_1.email)
        expect(page).not_to have_content user_2.email
        click_button 'Actions'
        accept_confirm do
          click_button 'Reset 2FA'
        end
        first_table_row = page.all('tbody tr').first
        expect(first_table_row).to have_content user_1.email
        expect(page).not_to have_content user_2.email
      end
    end
  end

  context 'if an admin wants to resend a self-assessment invitation' do
    it 'the admin can do that from the user panel' do
      visit admins_users_path(q: user_1.email)
      click_button 'Actions'
      accept_confirm do
        click_button 'Resend Invite'
      end
      expect(page).to have_content "You've re-sent #{user_1.email} their self-assessment email"
    end

    context 'if the user has already confirmed or is not a rep' do
      it 'the resend invite button is disabled' do
        visit admins_users_path(q: user_2.email)
        click_button 'Actions'
        expect(page).to have_button('Resend Invite', disabled: true)
      end
    end
  end

  context "when an admin updates a user's email address" do
    it 'works' do
      visit admins_users_path

      first_table_row = page.all('tbody tr').first
      within first_table_row do
        click_button 'Actions'
        click_button 'Edit user'
      end

      fill_in 'user_email', with: 'new_email@example.com'
      accept_confirm do
        click_button 'Update'
      end

      expect(page).to have_text 'User was successfully updated.'
      expect(page).to have_text 'new_email@example.com'
    end
  end
end
