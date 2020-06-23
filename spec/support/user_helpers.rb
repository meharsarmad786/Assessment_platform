module UserHelpers

  def sign_in_user(user = FactoryBot.create(:user))
    visit '/users/sign_in'
    fill_in 'user_email', with: user.email
    fill_in 'user_password', with: user.password
    click_button 'Log in'
  end
end