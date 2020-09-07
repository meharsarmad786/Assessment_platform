require 'rails_helper'

RSpec.describe 'Employee results', :js, :visual, type: :feature do
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  let!(:answer) { create(:answer, :progress) }
  let!(:answer2) { create(:answer, :progress) }
  # The owner of everything
  let(:user) { answer.submission.result.user }
  # The assessment we'll be tying stuff to
  let(:assessment) { answer.submission.assessment }
  # We'll move the assessment so it's owned by this org
  let(:organisation) { create(:organisation, :complete_with_info, owner: user) }
  let(:employee_answer) { create(:answer, :likert) }
  let(:employee_answer2) { create(:answer, :likert) }
  let(:mark_license_copy) { 'You can display your GEC Mark, in its original form, on your website and marketing materials.' }

  before do
    # The user has the name 'Cat'
    user.update!(name: "Cat")
    # Set answer2's submission answer's sumbission
    answer2.update!(submission_id: answer.submission.id)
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
    employee_answer2.question.update!(number: answer2.question.number)
    employee_answer2.question.section.update!(number: answer2.question.section.number)
    # The employees have submitted their responses
    employee_answer.submission.update!(assessment: assessment, submitted_at: Time.now)
    employee_answer2.submission.update!(assessment: assessment, submitted_at: Time.now)

    sign_in user
    visit '/'

    Sidekiq::Testing.inline! { click_link 'Close Assessment' }
    # Definitely seeing a possible race condition here with Sidekiq.
    visit '/'
  end

  scenario 'downloading a mark' do
    click_link 'Your Mark explained'
    expect(page).to have_content mark_license_copy
    Percy.snapshot page, name: RSpec.current_example.description
  end

  scenario 'is visually consistent' do
    expect(page).to have_content "Here are your employee results"
    Percy.snapshot page, name: 'A closed assessment dashboard'

    # This is the link title, not the copy. The copy is identical to the
    # self assessment widget.
    click_link 'View full employee results'

    click_on "Expand section #{employee_answer.question.section.number} question scores"
    click_on "Expand section #{employee_answer2.question.section.number} question scores"

    Percy.snapshot page, name: 'Viewing employee results with expanded sections'
  end
end
