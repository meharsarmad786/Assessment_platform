require 'rails_helper'

RSpec.describe 'Employee results', :js, :visual, type: :feature do
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  let!(:answer) { create(:answer, :progress) }
  # The owner of everything
  let(:user) { answer.submission.result.user }
  # The assessment we'll be tying stuff to
  let(:assessment) { answer.submission.assessment }
  # We'll move the assessment so it's owned by this org
  let(:organisation) { create(:organisation, :complete_with_info, owner: user, id: 120) }
  let(:employee_answer) { create(:answer, :likert) }
  let(:mark_license_copy) { 'You can display your GEC Membership Badge and GEC Award, in their original form, on your website and marketing materials.' }

  before do
    # The user has the name 'Cat'
    user.update!(name: 'Cat')
    # Join assessment up with survey being answered
    assessment.employee_survey = employee_answer.question.section.survey
    assessment.representative_survey = answer.question.section.survey
    # The user must be the organisation owner for that assessment.
    assessment.update!(organisation: organisation)
    # The assessment is in the employee assessment state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update!(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched

    # Pair the self assessment answers with the employee answers.
    # (Representative questions have corresponding employee assessment questions)
    employee_answer.question.update!(number: answer.question.number)
    employee_answer.question.section.update!(number: answer.question.section.number)
    # The employees have submitted their responses
    employee_answer.submission.update!(assessment: assessment, submitted_at: Time.now)
    # Add a comment so we can check what they look like
    employee_answer.update!(comment: 'This is a comment for Percy to check how it looks')
    # Add 'why this is important' to the question so we can check what that
    # looks like
    employee_answer.question.update!(why_important: 'This is important because Percy needs to check how it looks')

    sign_in_and_otp user
    visit '/'

    Sidekiq::Testing.inline! do
      click_link 'Close Assessment'
      visit '/'
    end
  end

  scenario 'downloading a mark' do
    click_link 'Your Badge explained'
    expect(page).to have_content mark_license_copy
    page.percy_snapshot page, name: RSpec.current_example.description
  end

  scenario 'is visually consistent' do
    resize_to 1_920, 4000 do
      expect(page).to have_content 'Here are your Staff results'
      # Wait for the section bar to load
      expect(page).to have_css '.test-colour-bar', visible: false
      page.percy_snapshot page, name: 'A closed assessment dashboard'

      # This is the link title, not the copy. The copy is identical to the
      # self assessment widget.
      click_link 'View full employee results'
      find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
      expect(page).to_not have_text 'Fetching results...'
      find("#expand-#{employee_answer.question.id}").click
      expect(page).to have_text 'Staff comments'

      page.percy_snapshot page, name: 'Viewing staff results with expanded sections'

      find('.text-center', text: 'Staff comments (1)').click
      page.percy_snapshot page, name: 'Viewing comments on question results'

      find('.text-center', text: 'Why this is important').click
      page.percy_snapshot page, name: 'Viewing why this question is important'
    end
  end
end
