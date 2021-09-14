require 'rails_helper'

RSpec.describe "Viewing tickbox answers", js: true do
  let!(:self_assessment_answer) { create(:answer, :progress) }
  let!(:answer) { create(:answer, :tick) }
  let(:question) { answer.question }
  let(:survey) { assessment.employee_survey }
  let(:assessment) { answer.submission.assessment }
  let(:organisation) { create(:organisation, :complete_with_info) }
  let!(:location1) { create(:location, assessment: assessment) }
  let!(:location2) { create(:location, assessment: assessment) }
  let!(:department1) { create(:department, assessment: assessment) }
  let!(:department2) { create(:department, assessment: assessment) }

  before do
    # Pair the self assessment answers with the employee answers.
    # (Representative questions have corresponding employee assessment questions)
    answer.question.update!(number: self_assessment_answer.question.number)
    answer.question.section.update!(survey: survey, number: self_assessment_answer.question.section.number)
    # The user must be the organisation owner for that assessment.
    assessment.update(organisation: organisation)
    # The assessment is in the employee assessment state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched

    sign_in_and_otp organisation.owner
    visit "/"
  end

  it "works" do
    close_assessment!
    visit "/assessments/#{assessment.id}/employee_results"
    click_button "Expand section #{question.section.number} question scores"
    click_button "Expand question #{question.section.number}.#{question.number} score"

    question.options.each do |option|
      expect(page).to have_text(option)
    end

    within("#test-question-#{question.id}-option-0") do
      # 'cos all answers were no.
      expect(page).to have_text("0\n%")
    end
  end

  context "if someone writes a comment with their answer" do
    before do
      answer.update!(comment: "Hello!!")
      close_assessment!
      visit "/assessments/#{assessment.id}/employee_results"
      click_button "Expand section #{question.section.number} question scores"
      click_button "Expand question #{question.section.number}.#{question.number} score"
    end

    it "result section displays that comment" do
      expect(page).to have_text("Employee comments (1)")
      # sleep 1000
      find('.pb-3', text: 'Employee comments (1)').click
      # click_link "View comments"
      expect(page).to have_content("Hello!!")
    end
  end

  context 'if someone gives positive answers' do
    let(:answer2) { create(:answer, :tick, question: question) }

    before do
      options = answer2.answer_value.options
      options.each do |key, _|
        options[key] = 1
      end
      answer2.answer_value.update!(options: options)

      answer2.submission.update(assessment: assessment, submitted_at: Time.now)
    end

    it 'shows the percentage result' do
      close_assessment!
      # This is the link title, not the copy. The copy is identical to the
      # self assessment widget.
      click_link 'View full employee results'

      click_on "Expand section #{question.section.number} question scores"
      click_button "Expand question #{question.section.number}.#{question.number} score" 

      within("#test-question-#{question.id}-option-0") do
        expect(page).to have_text("50\n%")
      end
    end

    context 'if employee submissions have locations and departments' do
      before do
        answer.submission.update!(
          assessment: assessment,
          location_id: location1.id,
          department_id: department1.id,
          submitted_at: Time.now
        )
        answer2.submission.update!(
          assessment: assessment,
          location_id: location2.id,
          department_id: department2.id,
          submitted_at: Time.now
        )
        close_assessment!
        visit "/assessments/#{assessment.id}/employee_results"
      end

      it "can filter the results by location" do
        expect(page).to have_content 'Filter Results'
        expect(page).to_not have_link 'Clear filters'
        expect(page).to_not have_content 'No results matching those filters.'
        click_button "Expand section #{question.section.number} question scores"
        click_button "Expand question #{question.section.number}.#{question.number} score"

        within("#test-question-#{question.id}-option-0") do
          expect(page).to have_text("50\n%")
        end

        # Apply a filter.
        click_button 'Filter results'
        click_button 'Location'
        check location1.name
        within ('.modal') do
          click_button 'Filter results'
        end
        click_button "Expand section #{question.section.number} question scores"
        click_button "Expand question #{question.section.number}.#{question.number} score"

        within("#test-question-#{question.id}-option-0") do
          expect(page).to have_text("0\n%")
        end
      end

      it "can filter the results by department" do
        expect(page).to have_content 'Filter Results'
        expect(page).to_not have_link 'Clear filters'
        expect(page).to_not have_content 'No results matching those filters.'
        click_button "Expand section #{question.section.number} question scores"
        click_button "Expand question #{question.section.number}.#{question.number} score"

        within("#test-question-#{question.id}-option-0") do
          expect(page).to have_text("50\n%")
        end

        # Apply a filter.
        click_button 'Filter results'
        click_button 'Department'
        check department1.name
        within ('.modal') do
          click_button 'Filter results'
        end
        click_button "Expand section #{question.section.number} question scores"
        click_button "Expand question #{question.section.number}.#{question.number} score"

        within("#test-question-#{question.id}-option-0") do
          expect(page).to have_text("0\n%")
        end
      end
    end
  end
end
