require 'rails_helper'

RSpec.describe 'Answering unfolding questions' do
  context 'as an employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment, :employee_assessment_launched) }
    let(:survey) { assessment.employee_survey }
    let(:organisation) { assessment.organisation }
    let!(:section) { create(:section, :business_employee, :with_questions, number: 1, survey: survey) }

    it 'shows unfolding questions if negative answer selected' do
      section.questions.second.update!(parent_question_id: section.questions.first.id)
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      expect(page).not_to have_text(section.questions.second.text)

      page.choose("answers_#{section.questions.first.id}_value_disagree")

      expect(page).to have_text(section.questions.second.text)
    end

    it 'shows unfolding questions if negative answer selected (reversed question)' do
      section.questions.second.update!(parent_question_id: section.questions.first.id)
      section.questions.first.update!(reverse_score: true)
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      expect(page).not_to have_text(section.questions.second.text)

      page.choose("answers_#{section.questions.first.id}_value_agree")

      expect(page).to have_text(section.questions.second.text)
    end

    it 'doesnt show unfolding questions if positive answer selected' do
      section.questions.second.update!(parent_question_id: section.questions.first.id)
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      expect(page).not_to have_text(section.questions.second.text)

      page.choose("answers_#{section.questions.first.id}_value_agree")

      expect(page).not_to have_text(section.questions.second.text)
    end

    it 'doesnt show unfolding questions if positive answer selected (reversed question)' do
      section.questions.second.update!(parent_question_id: section.questions.first.id)
      section.questions.first.update!(reverse_score: true)
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      expect(page).not_to have_text(section.questions.second.text)

      page.choose("answers_#{section.questions.first.id}_value_disagree")

      expect(page).to have_text(section.questions.second.text)
    end
  end
end
