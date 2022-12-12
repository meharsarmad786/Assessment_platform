require 'rails_helper'

RSpec.describe 'Filtering employee results by department', type: :feature, js: true do
  let!(:user) { create(:user, :confirmed) }

  # Some departments to filter by
  let(:department_1) { create(:department, name: 'Department 1') }
  let(:department_2) { create(:department, name: 'Department 2') }

  # Some answers to look for
  let!(:likert_answer_1) { create :answer, :likert }
  let!(:likert_answer_2) { create :answer, :likert, question: likert_answer_1.question }

  # Some comments to look for
  let!(:comment_1) { 'Comment for Department 1' }
  let!(:comment_2) { 'Comment for Department 2' }

  before do
    # Sort out the self-assessment step.
    assessment = create_self_assessment_closed_assessment_for_schools! user

    # Launch it
    assessment.transition_to! :employee_assessment_launched

    # Associate departments with it
    [department_1, department_2].each do |department|
      department.update(assessment: assessment)
    end

    # Tie the assessment to the survey created by the factories
    assessment.employee_survey = likert_answer_1.question.section.survey

    # Set the answer values
    likert_answer_1.answer_value.update!(chosen_option: :strongly_agree)
    likert_answer_2.answer_value.update!(chosen_option: :strongly_disagree)

    # And set the comments we'll look for
    likert_answer_1.update!(comment: comment_1)
    likert_answer_2.update!(comment: comment_2)

    # And set them up to have a distinct demographic we can look for
    likert_answer_1.submission.result.update!(sexuality: :heterosexual)
    likert_answer_2.submission.result.update!(sexuality: :lgbq)

    # And mark the submissions as submitted
    likert_answer_1.submission.update!({
      department: department_1,
      assessment: assessment,
      submitted_at: Time.now
    })
    likert_answer_2.submission.update!({
      department: department_2,
      assessment: assessment,
      submitted_at: Time.now
    })

    # Now sign in and close the assessment
    sign_in_and_otp user
    visit '/'
    close_assessment!
    click_link(title: 'View full employee results')
  end

  it 'works' do
    resize_to 1440, 1500 do
      expect(page).to have_text 'Your employees are finished'

      # Expecting to see 50/50 for the section
      expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-50-50')

      # Expecting to see the comments. Quick sanity check
      # Expand the section
      find("#expand-section-#{likert_answer_1.question.section.number}-question-scores").click
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      # Expand the question
      find("#expand-#{likert_answer_1.question.id}").click
      # Wait for it to load
      expect(page).to_not have_text 'Loading...'
      click_link('Employee comments (2)')
      expect(page).to have_text comment_1
      expect(page).to have_text comment_2

      # Now filter by department
      click_on('All Departments')
      click_on('Department 1')

      # Wait for the page to reload - wait for the question copy to disappear
      expect(page).to_not have_text likert_answer_1.question.title

      # Now should be 100%
      expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      # Should only see comment for this department
      find("#expand-section-#{likert_answer_1.question.section.number}-question-scores").click
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      # Expand the question
      find("#expand-#{likert_answer_1.question.id}").click
      # Wait for it to load
      expect(page).to_not have_text 'Loading...'

      # Only shows comment for this department
      click_link('Employee comments (1)')
      expect(page).to have_text comment_1

      # Check the demographics are showing the right results too (100% positive)
      within "#test-question-#{likert_answer_1.question.id}-demodata" do
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
      end

      # Now filter by department 2 and check that the demographics change.
      click_on('Department 1')
      click_on('Department 2')
      # Wait for the page to reload - wait for the question copy to disappear
      expect(page).to_not have_text likert_answer_1.question.title
      # Now should be 100% negative
      expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      # Should only see comment for this department
      find("#expand-section-#{likert_answer_1.question.section.number}-question-scores").click
      # Wait for it to load
      expect(page).to_not have_text 'Fetching results'
      # Expand the question
      find("#expand-#{likert_answer_1.question.id}").click
      # Wait for it to load
      expect(page).to_not have_text 'Loading...'

      # Only shows comment for this department
      click_link('Employee comments (1)')
      expect(page).to have_text comment_2

      # Check the demographics are showing the right results too (100% positive)
      within "#test-question-#{likert_answer_1.question.id}-demodata" do
        expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
      end
    end
  end
end
