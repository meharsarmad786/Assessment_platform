# For all feature tests.
# Signs in the admin and then updates the `last_otp_at`.
def admin_sign_in_and_otp(admin)
  sign_in admin
  visit '/admins/one_time_password'
  totp = ROTP::TOTP.new(admin.otp_secret)
  otp = totp.now
  fill_in 'otp_attempt', with: otp
  click_button 'Verify'
  # Wait for page to submit
  expect(page).to_not have_button('Verify')
end

#TODO: edit for bisiness once business data removed
# Creates assessment for a user and migrates to the :self_assessment_closed state
def create_self_assessment_closed_assessment!(user)
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  answer = create(:answer, :progress)
  # The assessment we'll be tying stuff to
  assessment = answer.submission.assessment
  # We'll move the assessment so it's owned by this org
  organisation = create(:organisation, :complete_with_info, owner: user)
  answer.submission.result.update!(user: user)
  # The user must be the organisation owner for that assessment.
  # Also add a country so that the profile looks complete
  assessment.update!(organisation: organisation, country: create(:country))
  # The assessment is in the employee assessment state
  assessment.transition_to! :setting_up
  assessment.transition_to! :self_assessment_launched
  answer.submission.update!(submitted_at: Time.now)
  assessment.transition_to! :self_assessment_closed

  assessment
end

# TODO: delet this once  business code removed
def create_self_assessment_closed_assessment_for_schools!(user)
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  answer = create(:answer, :progress2)
  # The assessment we'll be tying stuff to
  assessment = answer.submission.assessment
  # We'll move the assessment so it's owned by this org
  organisation = create(:organisation, :school, :complete_with_info2, owner: user)
  answer.submission.result.update!(user: user)
  # The user must be the organisation owner for that assessment.
  # Also add a country so that the profile looks complete
  assessment.update!(organisation: organisation, country: create(:country))
  # The assessment is in the employee assessment state
  assessment.transition_to! :setting_up
  assessment.transition_to! :self_assessment_launched
  answer.submission.update!(submitted_at: Time.now)
  assessment.transition_to! :self_assessment_closed

  assessment
end
