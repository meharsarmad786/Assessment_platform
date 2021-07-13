require 'rails_helper'

RSpec.describe 'Resuming a self assessment' do
  let!(:section) { FactoryBot.create(:section, :business_representative, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :business_representative, :with_questions, number: 2, survey: section.survey)}
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }
  let!(:assessment_survey) { AssessmentSurvey.create(assessment: assessment, survey: section.survey, respondent_type: section.survey.respondent_type) }
  let(:user) { FactoryBot.create :user, :confirmed }

  context 'as a rep with a location and a completed section' do
    let!(:locations) { FactoryBot.create_list :location, 5, :with_representative, organisation: assessment.organisation }

    before do
      locations.first.update(representative: user)
    end

    it 'takes me to the next section' do
      sign_in user
      visit '/'
      click_link 'Complete Self Assessment'
      complete_self_assessment_section(section)
      click_button 'Next'
      visit '/'
      click_link 'Complete Self Assessment'
      expect(page).to have_content section_2.lead
    end
  end

  context 'as an owner (e.g. no location)' do
    before do
      assessment.organisation.update(owner: user)
      sign_in user
      visit '/'
      click_link 'Complete Self Assessment'
    end

    context 'with a partially complete section' do
      before do
        page.choose("answers_#{section.questions.first.id}_yes")
        click_button 'Next'
      end

      it 'takes me to that section' do
        visit '/'
        click_link 'Complete Self Assessment'
        expect(page).to have_content section.lead
      end
    end

    context 'with a fully complete section' do
      before do
        complete_self_assessment_section(section)
        click_button 'Next'
      end

      it 'takes me to the next section' do
        visit '/'
        click_link 'Complete Self Assessment'
        expect(page).to have_content(section_2.lead)
      end
    end

    context 'with both complete sections but not fully submitted' do
      before do
        complete_self_assessment_section(section)
        click_button 'Next'
        complete_self_assessment_section(section_2)
        click_button 'Save progress'
      end

      it 'takes you to the last section' do
        visit '/'
        click_link 'Complete Self Assessment'
        expect(page).to have_content(section_2.lead)
      end
    end
  end

end
