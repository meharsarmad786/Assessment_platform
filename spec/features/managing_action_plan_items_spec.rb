require 'rails_helper'

RSpec.feature 'When managing action plan items', type: :feature, js: true do
  let!(:organisation) { create(:organisation, :complete_with_info) }

  let!(:rep_answer) { create(:answer, :progress) }
  let!(:assessment) { rep_answer.submission.assessment }
  let!(:employee_answer) { create(:answer, :likert) }

  let!(:recommendation) { create :recommendation, question: employee_answer.question }

  before do
    Capybara.current_session.current_window.resize_to(1440, 900)
    assessment.update!(organisation: organisation)
    sign_in_and_otp organisation.owner
    complete_assessment(organisation, assessment, rep_answer, employee_answer)

    visit "/assessments/#{assessment.id}/employee_results"
    find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
    find("#expand-#{employee_answer.question.id}").click
  end

  context 'creating and adding an action plan item to the list' do
    it 'can be done from the employee results page' do
      click_button 'Add to plan'
      expect(page).not_to have_text 'Add to plan'
      expect(page).to have_text 'Added to plan'
      click_link 'Action plan'
      expect(page).to have_content recommendation.title
    end

    context 'for a particular recommendation' do
      before do
        click_button 'Add to plan'
        expect(page).to have_text 'Added to plan'

        visit "/assessments/#{assessment.id}/employee_results"
        find("#expand-section-#{employee_answer.question.section.number}-question-scores").click
        find("#expand-#{employee_answer.question.id}").click
      end

      it 'can be done only once' do
        expect(page).not_to have_text 'Add to plan'
        expect(page).to have_text 'Added to plan'
      end
    end
  end

  context 'with an already existing action plan item', js: true do
    let!(:action_plan_item) { create :action_plan_item, organisation: organisation }
    before do
      click_link 'Action plan'
    end

    it 'can be successfully deleted from the action plan page' do
      expect(page).to have_content action_plan_item.title
      find('.summary-arrow').click

      expect(page).to have_link 'Delete'
      click_on 'Delete'
      page.accept_alert

      expect(page).not_to have_content action_plan_item.title
      expect(page).to have_text 'Currently there are no items in your action plan.'
    end
  end
end
