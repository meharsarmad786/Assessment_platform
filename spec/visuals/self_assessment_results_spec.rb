require 'rails_helper'

RSpec.describe 'Self assessment results', :js, :visual, type: :feature do
  let!(:country) { create :country }
  let!(:answer) { create(:answer, :progress) }
  let(:user) { answer.submission.result.user }
  let!(:assessment) { answer.submission.assessment }
  let(:question) { answer.question }
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }
  let!(:tick_answer) { create(:answer, :tick) }
  let!(:tick_answer2) { create(:answer, :tick, question: tick_answer.question) }
  let(:resource_title) { 'TEST Dashboard - Education resource' }
  let(:resource_id) { '6402216' }
  let(:educational_setting_type) { EducationalSettingType.names.sample }

  scenario 'is visually consistent' do
    # Tie the assessment up to the question
    assessment.representative_survey = question.section.survey
    # And join the other questions up
    tick_answer.question.section.update(survey: assessment.representative_survey)

    # Add a flag
    question.update!(important: true)
    answer.answer_value.update!(chosen_option: :no)

    # Add a resource
    answer.question.update(resource_one: resource_id)

    # Add some tick answers
    tick_answer.submission.update!(submitted_at: Time.now, assessment: assessment)
    tick_answer2.submission.update!(submitted_at: Time.now, assessment: assessment)
    options = tick_answer2.answer_value.options
    options.each do |key, _|
      options[key] = 1
    end
    tick_answer2.answer_value.update!(options: options)

    # Transition and set up
    assessment.organisation.update!(owner: user)
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    sign_in_and_otp user
    visit '/'

    # Fill in company profile so we can get to results
    click_link 'Complete profile'
    fill_in 'organisation[urn]', with: '1234'
    select country.name

    fill_in 'organisation_urn', with: '111111'
    select educational_setting_type, from: 'organisation_educational_setting_type'
    fill_in 'organisation_website', with: FFaker::Internet.http_url
    fill_in 'organisation_cluster_chain_or_mat', with: 'No'
    check 'organisation_owner_is_senior'
    fill_in 'organisation_represented_organisation', with: FFaker::Company.name
    choose 'organisation_student_body_makeup_mixed_sex'
    fill_in 'organisation[reason_for_signup]', with: reason_for_signup

    fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
    fill_in 'assessment_age_phase', with: 'Key Stage 4'
    fill_in 'assessment_students_on_role', with: rand(1000)
    fill_in 'assessment_full_time_staff', with: rand(1000)
    fill_in 'assessment_part_time_staff', with: rand(1000)
    fill_in 'assessment_focusing_on_whole_setting', with: 'Yes'
    click_button 'Confirm'

    # Go and view the results
    click_link 'View full results'

    # Expand stuff
    find("#expand-section-#{tick_answer.question.section.number}-question-scores").click
    find("#expand-#{tick_answer.question.id}").click
    find("#expand-section-#{answer.question.section.number}-question-scores").click
    find("#expand-#{tick_answer2.question.id}").click

    page.percy_snapshot page, name: 'Viewing self assessment results'
  end
end
