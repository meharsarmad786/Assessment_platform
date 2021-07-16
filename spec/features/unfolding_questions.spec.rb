require 'rails_helper'

RSpec.describe 'Answering unfolding questions' do
  context 'as an employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment, :employee_assessment_launched) }
    let(:survey) { assessment.employee_survey }
    let(:organisation) { assessment.organisation }
    let!(:section) { create(:section, :business_employee, :with_questions, number: 1, survey: survey) }

    it 'saves your progress, brings you back to the section' do
      section.questions.second.update!(parent_question_id: section.questions.first.id)
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      page.choose("answers_#{section.questions.first.id}_value_disagree")

      expect(page).to have_selector("#unfolding_question_#{section.questions.first.id}")
    end
  end
end
