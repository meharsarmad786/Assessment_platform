require 'rails_helper'

RSpec.describe 'Signup', type: :feature do
  let(:email) { FFaker::Internet.email }
  let(:password) { FFaker::Internet.password }

  it 'works' do
    visit  '/'
    click_link 'Membership options'
    expect(page).to have_content 'Great!'
    fill_in 'user_email', with: email
    fill_in 'user_password', with: password
    fill_in 'user_password_confirmation', with: password
    click_button 'Send confirmation'
    expect(page).to have_content 'A message with a confirmation link has been sent to your email address. Please follow the link to activate your account'
    expect(current_path).to eq confirm_email_path
  end
end
