require 'rails_helper'

RSpec.feature "Admin access", type: :feature do
  let!(:user) { FactoryBot.create :user, email: 'jonathan@example.com' }
  let!(:user2) { FactoryBot.create :user, email: 'lizzie@example.com' }

  context 'signing in as an admin' do
    let!(:admin) { FactoryBot.create :admin, :peviously_signed_in }
    
    before do
      admin_sign_in_and_otp admin
      visit admins_users_path
    end

    it 'shows you a list of users' do
      expect(page).to have_content user.email
    end

    it 'shows the Admin banner' do
      expect(page).to have_content 'You are in Admin mode.'
    end

    it 'list of users can be filtered' do
      expect(page).to have_content user.email
      expect(page).to have_content user2.email
      fill_in 'q', with: 'lizzie'
      click_button 'Search'
      expect(page).to_not have_content user.email
      expect(page).to have_content user2.email
    end

    context 'with an assessment in the :self_assessment_closed state' do
      let!(:user3) { FactoryBot.create :user, :confirmed, :with_otp_enabled }

      before do
        create_self_assessment_closed_assessment!(user3)
        # Refresh the page
        visit admins_users_path
      end

      it 'the admin can impersonate users' do
        find("a[href='#{impersonate_user_path(user3)}']").click
        expect(page).to have_content 'You are in Admin mode.'
        expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        href = launch_employee_assessments_assessment_path(user3.owner_of.current_assessment)
        expect(page).to have_link("Launch Assessment", href: href )
      end

      it 'the banner changes based on context' do
        visit root_path
        expect(page).to have_content 'You are in Admin mode.'
        click_link 'Visit the admin users page'
        find("a[href='#{impersonate_user_path(user3)}']").click
        expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        href = launch_employee_assessments_assessment_path(user3.owner_of.current_assessment)
        expect(page).to have_link("Launch Assessment", href: href )
        click_link 'Stop impersonating this user'
        expect(page).to_not have_content 'Visit the admin users page'
        expect(page).to_not have_content "You (#{admin.email}) are signed in as #{user3.email}"
        expect(current_path).to eq admins_users_path
      end

      it 'the admin can stop impersonating a user' do
        find("a[href='#{impersonate_user_path(user3)}']").click
        expect(page).to have_content 'You are in Admin mode.'
        expect(page).to have_content "You (#{admin.email}) are signed in as #{user3.email}"
        find("a[href='#{stop_impersonating_user_path(user3)}']").click
        expect(page).to have_content 'You are in Admin mode.'
        expect(page).to_not have_content "You (#{admin.email}) are signed in as #{user3.email}"
        expect(page).to have_content user.email
        expect(page).to have_content user2.email
      end

      it 'the admins cannot view the admin page while impersonating a user' do
        find("a[href='#{impersonate_user_path(user3)}']").click
        visit admins_users_path
        expect(page).to have_content 'You cannot visit the Admin page while impersonating a User.'
      end
    end
  end

  context 'signing in as an admin for the first time' do
    let!(:admin) { FactoryBot.create :admin }
    
    before do
      visit new_admin_session_path
    end
    
    it 'sets up OTP and then shows you a list of users' do
      # First login
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      # Then set up the OTP
      # Get the secret from the hidden input field. It's a bit sneaky but easier
      # than scanning the QR code...
      otp_secret = page.find('#otp_secret', visible: false).value
      totp = ROTP::TOTP.new(otp_secret)
      otp = totp.now
      fill_in :otp_attempt, with: otp
      click_button 'Submit'

      expect(page).to have_content user.email
    end

    it 'the admin is prompted again if they fail to setup their OTP correctly' do
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      expect(page).to have_content 'Set up an OTP for your Admin account'

      fill_in :otp_attempt, with: 'Not a OTP'
      click_button 'Submit'

      expect(page).to have_content 'Set up an OTP for your Admin account'

      otp_secret = page.find('#otp_secret', visible: false).value
      totp = ROTP::TOTP.new(otp_secret)
      otp = totp.now
      fill_in :otp_attempt, with: otp
      click_button 'Submit'

      expect(page).to have_content user.email
    end

    it 'the admin cannot skip past the OTP setup' do
      fill_in 'admin_email', with: admin.email
      fill_in 'admin_password', with: admin.password
      click_button 'Log in'

      expect(page).to have_content 'Set up an OTP for your Admin account'

      visit admins_users_path

      expect(page).to have_content 'Set up an OTP for your Admin account'
      expect(page).to have_current_path new_admins_otp_secret_path
    end
  end
end
