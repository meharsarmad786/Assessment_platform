require 'rails_helper'

RSpec.describe 'Signin', type: :feature do
  include ActiveSupport::Testing::TimeHelpers

  let!(:assessment) { create :assessment }
  let(:user) { assessment.organisation.owner }

  it 'works' do
    visit '/'
    click_link 'Sign In', match: :first
    expect(page).to have_content 'Welcome'
    expect(page).to have_content 'Please sign in'
    fill_in 'user_email', with: user.email
    fill_in 'user_password', with: user.password
    click_button 'Sign in'
    expect(page).to have_content 'Please enter a one-time password'
  end

  it 'tracks a sign in event with Mixpanel' do
    visit '/'
    click_link 'Sign In', match: :first
    expect(page).to have_content 'Welcome'
    expect(page).to have_content 'Please sign in'
    fill_in 'user_email', with: user.email
    fill_in 'user_password', with: user.password
    expect { click_button 'Sign in' }.to change {
      $tracker_log.length
    }.by 4
  end

  it 'sends an event to Mixpanel with the correct data' do
    visit '/'
    click_link 'Sign In', match: :first
    expect(page).to have_content 'Welcome'
    expect(page).to have_content 'Please sign in'
    fill_in 'user_email', with: user.email
    fill_in 'user_password', with: user.password
    click_button 'Sign in'

    # Check whether event properties are right
    tracked_event = $tracker_log.find do |event|
      event[:type] == :event
    end
    parsed_event_message = JSON.parse(tracked_event[:message])

    # Look at message data, specifically the event name
    expect(parsed_event_message['data']['event']).to eq('Log In')

    # Look at event properties
    parsed_event_message_details = parsed_event_message['data']['properties']

    expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{user.id}")
    expect(parsed_event_message_details.dig('User Role')).to eq('Owner')

    # Check whether profile properties are right
    # 1. Check first login - (set_once)
    tracked_profile = $tracker_log.find do |event|
      event[:type] == :profile_update &&
      event[:message].include?('$set_once')
    end
    parsed_profile_message = JSON.parse(tracked_profile[:message])
    expect(parsed_profile_message['data']['$set_once'].dig('First Login').to_date).to eq(Date.current)

    # 2. Check number of logins - (increment)
    tracked_profile = $tracker_log.find do |event|
      event[:type] == :profile_update &&
      event[:message].include?('$add')
    end
    parsed_profile_message = JSON.parse(tracked_profile[:message])
    expect(parsed_profile_message['data']['$add'].dig('Number of Logins')).to eq(1)

    # 3. Check the rest of people properties - (set)
    tracked_profile = $tracker_log.find do |event|
      event[:type] == :profile_update &&
      event[:message].include?('"$set":')
    end
    parsed_profile_message = JSON.parse(tracked_profile[:message])
    parsed_profile_message_details = parsed_profile_message['data']['$set']

    expect(parsed_profile_message_details.dig('$email')).to eq(user.email)
    expect(parsed_profile_message_details.dig('Last Login').to_date).to eq(Date.current)
    expect(parsed_profile_message_details.dig('Organisation Name')).to eq(user.organisation.name)
    expect(parsed_profile_message_details.dig('Organisation Type')).to eq(user.organisation.organisation_type)
  end

  context 'with no recent one-time password' do
    before do
      user.update(last_otp_at: 7.days.ago.to_i)
      visit '/'
      click_link 'Sign In', match: :first
      expect(page).to have_content 'Welcome'
      expect(page).to have_content 'Please sign in'
      fill_in 'user_email', with: user.email
      fill_in 'user_password', with: user.password
      click_button 'Sign in'
    end

    it 'asks for a one-time password' do
      expect(page).to_not have_content 'Signed in successfully'
      expect(page).to have_content 'Please enter a one-time password'
    end

    it 'can log in with a one-time password' do
      totp = ROTP::TOTP.new(user.otp_secret)
      otp = totp.now
      fill_in 'otp_attempt', with: otp
      click_button 'Verify'
      expect(page).to have_content 'Signed in successfully'
      expect(page).to have_content 'Your Dashboard'
    end

    context 'providing an incorrect one-time password' do
      it 'does not work' do
        fill_in 'otp_attempt', with: 'wrong_otp'
        click_button 'Verify'
        expect(page).to have_content 'Please enter a one-time password'
        expect(page).to have_content 'The code you provided was invalid'
      end
    end
  end

  context 'if you sign in twice' do
    it 'you are asked to OTP both times' do
      # Devise login
      visit '/'
      click_link 'Sign In', match: :first
      expect(page).to have_content 'Welcome'
      expect(page).to have_content 'Please sign in'
      fill_in 'user_email', with: user.email
      fill_in 'user_password', with: user.password
      click_button 'Sign in'

      # OTP login
      totp = ROTP::TOTP.new(user.otp_secret)
      otp = totp.now
      fill_in 'otp_attempt', with: otp
      click_button 'Verify'

      # Sign out
      click_link 'Sign Out', match: :first

      travel 60.seconds do
        # Devise login
        click_link 'Sign In', match: :first
        expect(page).to have_content 'Welcome'
        expect(page).to have_content 'Please sign in'
        fill_in 'user_email', with: user.email
        fill_in 'user_password', with: user.password
        click_button 'Sign in'

        # OTP login
        totp = ROTP::TOTP.new(user.otp_secret)
        otp = totp.now
        fill_in 'otp_attempt', with: otp
        click_button 'Verify'

        expect(page).to have_content 'Signed in successfully'
        expect(page).to have_content 'Your Dashboard'
      end
    end
  end
end
