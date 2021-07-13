require 'rails_helper'

RSpec.describe 'Resuming an employee assessment' do
  let(:email) { FFaker::Internet.email }
  let(:assessment) { create(:assessment, :employee_assessment_launched) }
  let(:organisation) { assessment.organisation }
  let!(:section) { create(:section, :business_employee, :with_questions, number: 1) }
  let(:survey) { section.survey }
  let!(:section_2) { create(:section, :business_employee, :with_questions, number: 2, survey: survey) }
  let!(:assessment_survey) { AssessmentSurvey.create(assessment: assessment, survey: survey, respondent_type: survey.respondent_type) }

  def visit_magic_link
    token = MagicLink.for(email, organisation)
    visit employees_sign_in_path(token: token)
  end

  before do
    # They all need to 'start'
    visit_magic_link
    click_link "Let's do this!"
  end

  context 'with no complete sections' do
    it 'takes you to the first section' do
      # Make a new magic link and visit again
      visit_magic_link
      expect(page).to have_text(section.lead)
    end
  end

  context 'with a half-completed section' do
    before do
      page.choose("answers_#{section.questions.first.id}_value_agree")
      click_button 'Continue'
      # And come back
      visit_magic_link
    end

    it 'takes you to that section' do
      expect(page).to have_content section.questions.first.title
      # That chosen option should still be chosen
      expect(find_field("answers_#{section.questions.first.id}_value_agree")).to be_checked
    end

    context 'if the assessment is closed while you are submitting answers' do
      before do
        assessment.transition_to! :employee_assessment_closed
      end

      it 'shows a message to say the assessment is unavailable' do
        page.choose("answers_#{section.questions.second.id}_value_agree")
        click_button 'Continue'
        expect(page).to have_content 'Sorry, that assessment is unavailable'
      end
    end
  end

  context 'with a complete section' do
    it 'takes you to the next incomplete section' do
      # Complete the first section
      complete_likert_section(section)
      click_button 'Continue'

      # Come back
      visit_magic_link

      # Not the first section...
      expect(page).to_not have_content(section.lead)
      # ...the second one!
      expect(page).to have_content(section_2.lead)
    end
  end

  context 'after completing all sections' do
    it 'takes you to the demographic page' do
      complete_likert_section(section)
      click_button 'Continue'
      complete_likert_section(section_2)
      click_button 'Continue'

      # Come back
      visit_magic_link

      expect(page).to have_content 'Before you finish...'
    end
  end

  context 'if the assessment was closed in the meantime' do
    before do
      assessment.transition_to! :employee_assessment_closed
    end

    it 'shows a message to say the assessment is unavailable' do
      visit_magic_link
      expect(page).to have_content 'Sorry, that assessment is unavailable'
    end
  end


end
