require 'rails_helper'

RSpec.describe 'Filtering self assessment results as a rep', type: :feature, js: true do
  context 'as a logged in user' do
    let(:user) { create(:user, :confirmed) }
    let!(:section) { create(:section, :business_representative, number: 1) }
    let!(:question) { create :question, :progress, section: section }
    let!(:organisation) { create :organisation, owner: user }
    let!(:assessment) { create :assessment, :self_assessment_launched, organisation: organisation, representative_survey: section.survey }
    let!(:locations) { create_list :location, 2, :with_representative, assessment: assessment }
    let(:rep) { locations.first.representative }

    before do
      locations.second.update(representative: rep)
      rep.update(confirmed_at: Time.now)
      sign_in_and_otp rep
      visit '/'
    end

    context 'if self-assessment has been completed' do
      before do
        within("#test-self-assessment-#{locations.first.id}") do
          click_link('Complete Self Assessment')
        end
        page.choose("answers_#{question.id}_yes")
        click_button 'Submit Assessment'
        click_link('Complete Self Assessment')
        page.choose("answers_#{question.id}_no")
        click_button 'Submit Assessment'
        click_link 'View full results'
      end

      it 'reps can view the results for different locations' do
        expect(page).to have_content locations.first.name
        green_score = first(:css, '.text-green-score')
        expect(green_score).to have_text('1')
        red_score = first(:css, '.text-red-score', visible: false)
        expect(red_score).to have_text(:all, '0')

        click_button locations.first.name
        click_link locations.second.name
        expect(page).to have_current_path(assessment_self_assessment_results_path(assessment, location: locations.second.id))
        expect(page).to have_content locations.second.name
        expect(page).not_to have_content locations.first.name
        green_score = first(:css, '.text-green-score', visible: false)
        expect(green_score).to have_text(:all, '0')
        red_score = first(:css, '.text-red-score')
        expect(red_score).to have_text('1')

        click_button locations.second.name
        click_link locations.first.name
        expect(page).to have_current_path(assessment_self_assessment_results_path(assessment, location: locations.first.id))
        expect(page).to have_content locations.first.name
        expect(page).not_to have_content locations.second.name
        green_score = first(:css, '.text-green-score')
        expect(green_score).to have_text('1')
        red_score = first(:css, '.text-red-score', visible: false)
        expect(red_score).to have_text(:all, '0')
      end

      it 'reps cannot view the overall results' do
        expect(page).not_to have_content 'Overall'

        click_button locations.first.name
        click_link locations.second.name

        expect(page).not_to have_content 'Overall'

        click_button locations.second.name
        click_link locations.first.name

        expect(page).not_to have_content 'Overall'
      end
    end
  end
end
