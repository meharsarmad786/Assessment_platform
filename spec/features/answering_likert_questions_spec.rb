require 'rails_helper'

RSpec.describe 'Answering likert questions' do
  context 'as an employee' do
    let(:assessment) { create(:assessment, :employee_assessment_launched) }
    let!(:section) { create(:section, :employee, :with_questions, number: 1, survey: assessment.employee_survey) }
    let!(:submission) { create :submission, :employee }
    let(:email) { FFaker::Internet.email }
    let(:token) { MagicLink.for(email, assessment.organisation) }

    before do
      Question.update_all(has_comments: true)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
    end

    it 'saves your answers' do
      option = "answers_#{section.questions.first.id}_value_agree"
      page.choose(option)
      click_button 'Save progress'
      expect(page).to have_checked_field(option)
    end

    it 'saves your comments' do
      option = "answers_#{section.questions.first.id}_value_agree"
      page.choose(option)

      # Submit a comment
      fill_in "answers_#{section.questions.first.id}_comment", with: 'Comment!'

      click_button 'Save progress'

      find("#answers_#{section.questions.first.id}_comment_box").click
      expect(page).to have_text('Comment!')
    end
  end

  context 'as a student', js: true do
    let(:organisation) { create :organisation, :with_student_surveys_enabled }
    let!(:assessment) { create :assessment, :employee_assessment_processed, :with_country, organisation: organisation }
    let!(:section) { create(:section, :with_questions, :student, number: 1) }
    let(:owner) { organisation.owner }
    let!(:submission) { create :submission, :student, assessment: assessment }

    # Active Survey (student) is required for #launch_student_survey!
    let(:survey) { create :survey, :student }
    let!(:active_student_survey) { ActiveSurvey.create(survey: survey, respondent_type: :student) }

    before do
      Question.update_all(has_comments: true, required: false)

      # Launch Student Survey
      assessment.organisation.update(student_surveys_enabled_at: Time.now)
      sign_in_and_otp owner
      visit root_path
      expect(page).to have_content('Launch Student Survey')
      click_link 'Launch Survey'
      expect(page).to have_content('You have launched your Student Surveys')
      assessment.student_survey = section.survey
      sign_out owner

      # Access Student Survey as a student
      visit "/organisations/#{assessment.reload.organisation.id}/student_surveys/start"
      section.reload
      expect(page).to have_content('Welcome!')
      click_link "Let's go!"
    end

    it 'does not have a button to save progress' do
      expect(page).to_not have_button 'Save progress'
    end

    it 'can comment on likert questions' do
      first_question = section.questions.first
      first_question.update(required: true)
      first_question.reload

      # required questions have red asterisks
      expect(page).to have_content "#{first_question.title} *"

      # Answer a question
      option = "answers_#{first_question.id}_value_agree"
      page.choose(option)

      # Submit a comment
      find("#answers_#{section.questions.first.id}_comment_box").click
      fill_in "answers_#{section.questions.first.id}_comment", with: 'Comment!'

      click_button 'Continue'
      expect(page).to_not have_content 'Please complete all the questions'
    end

    it 'can comment on likert N/A questions' do
      first_question = section.questions.first
      first_question.update(response_type: 'likert_na', required: true)
      first_question.reload

      # required questions have red asterisks
      expect(page).to have_content "#{first_question.title} *"

      # Answer a question
      option = "answers_#{first_question.id}_value_agree"
      page.choose(option)

      # Submit a comment
      find("#answers_#{section.questions.first.id}_comment_box").click
      fill_in "answers_#{first_question.id}_comment", with: 'Comment!'

      click_button 'Continue'
      expect(page).to_not have_content 'Please complete all the questions'
    end

    it 'registers all likert answers (can finish section)' do
      Question.update_all(required: true)
      section.questions.each do |question|
        # Answer a question
        option = "answers_#{question.id}_value_agree"
        page.choose(option)
      end

      click_button 'Continue'
      # TODO: Change this expectation to something from the demographics page when the view is finished
      # Also, might break without a country in app/views/staff_surveys/edit.html.haml
      expect(page).to_not have_content section.lead
    end
  end
end
