require 'rails_helper'

RSpec.describe 'Viewing tickbox answers', js: true do
  let!(:self_assessment_answer) { create(:answer, :progress) }
  let!(:answer) { create(:answer, :tick) }
  let(:question) { answer.question }
  let(:survey) { assessment.employee_survey }
  let(:assessment) { answer.submission.assessment }
  let(:organisation) { create(:organisation, :complete_with_info) }
  let!(:location1) { create(:location, assessment: assessment) }
  let!(:location2) { create(:location, assessment: assessment) }
  let!(:department1) { create(:department, assessment: assessment) }
  let!(:department2) { create(:department, assessment: assessment, name: 'Second department') }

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
    visit '/'
  end

  it 'works' do
    close_assessment!
    visit "/assessments/#{assessment.id}/survey_results/staff"
    find("#expand-section-#{question.section.number}-question-scores").click
    el = find("#expand-#{question.id}")
    page.scroll_to(el, :center)
    el.click

    question.options.each do |option|
      expect(page).to have_text(option)
    end

    within("#test-question-#{question.id}-option-0") do
      # 'cos all answers were no.
      expect(page).to have_text("0\n%")
    end
  end

  context 'if someone writes a comment with their answer' do
    it 'result section displays that comment' do
      # set up assessment.
      answer.update!(comment: 'Hello!!')
      close_assessment!

      # setting a fixed size so that the question_element does not get pushed out of the view.
      resize_to 1920, 2400 do
        visit "/assessments/#{assessment.id}/survey_results/staff"
        section_element = find("#expand-section-#{question.section.number}-question-scores")
        section_element.click
        page.scroll_to(section_element, :center)
        question_element = find("#expand-#{question.id}")
        page.scroll_to(question_element, :center)
        question_element.click

        expect(page).to have_text('Their comments (1)')
        find('.text-center', text: 'Their comments (1)').click
        expect(page).to have_content('Hello!!')
      end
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
      # setting a fixed size so that the question_element does not get pushed out of the view.
      resize_to 1920, 2400 do
        # This is the link title, not the copy. The copy is identical to the
        # self assessment widget.
        click_link 'View full employee results'
        section_element = find("#expand-section-#{question.section.number}-question-scores")
        section_element.click
        page.scroll_to(section_element, :center)

        question_element = find("#expand-#{question.id}")
        page.scroll_to(question_element, :center)
        question_element.click

        within("#test-question-#{question.id}-option-0") do
          expect(page).to have_text("50\n%")
        end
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
        visit "/assessments/#{assessment.id}/survey_results/staff"
      end
    end
  end
end
