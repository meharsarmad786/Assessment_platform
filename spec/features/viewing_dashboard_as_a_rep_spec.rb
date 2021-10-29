require 'rails_helper'

RSpec.feature 'Viewing the dashboard as a rep', type: :feature, js: true do
  context 'as a logged in rep' do
    let(:user) { create(:user, :confirmed) }
    let!(:section) { create(:section, :business_representative, number: 1) }
    let!(:question) { create :question, :progress, section: section }
    let!(:organisation) { create :organisation, owner: user }
    let!(:assessment) { create :assessment, :self_assessment_launched, organisation: organisation, representative_survey: section.survey }
    let!(:locations) { create_list :location, 2, :with_representative, assessment: assessment }
    let(:rep) { locations.first.representative }

    before do
      rep.update(confirmed_at: Time.now)
      sign_in_and_otp rep
      visit '/'
    end

    it 'can see the self-assessment widget on the dashboard' do
      expect(page).to have_content "#{rep.representative_for.first.name} Self Assessment"
    end

    it 'can see the sample resources widget on the dashboard' do
      expect(page).to have_content 'Your eLearning modules will appear here'
    end

    context 'completing the self assessment' do
      before do
        click_link 'Complete Self Assessment'
        complete_self_assessment_section(section)
        click_button 'Submit Assessment'
      end

      it 'works' do
        expect(page).to have_current_path root_path
        expect(page).to have_content 'Thank you for completing your Self Assessment'
      end

      it 'removes the location self-assessment widget from the dashboard' do
        expect(page).to have_current_path root_path
        expect(page).to_not have_content "#{locations.first.name} Self Assessment"
      end

      context 'viewing resources' do
        it 'can see the resources widget on the dashboard' do
          expect(page).to have_content 'Here are some recommended resources'
          expect(page).to have_link 'View all resources'
        end

        it 'rep can view resources page' do
          click_link 'View all resources'
          expect(page).to have_content 'TEST Dashboard - Business resource'
        end
      end
    end

    context 'for two locations' do
      before do
        locations.second.update(representative: rep)
        visit '/'
      end

      it 'can see two widgets on the dashboard' do
        expect(page).to have_content "#{locations.first.name} Self Assessment"
        expect(page).to have_content "#{locations.second.name} Self Assessment"
      end

      context 'filling out both self-assessments' do
        it 'works' do
          within("#test-self-assessment-#{locations.first.id}") do
            click_link('Complete Self Assessment')
          end
          complete_self_assessment_section(section)
          click_button 'Submit Assessment'
          expect(page).to have_content 'Thank you for completing your Self Assessment'
          expect(page).to_not have_content "#{locations.first.name} Self Assessment"
          expect(page).to have_content "#{locations.second.name} Self Assessment"
          click_link('Complete Self Assessment')
          complete_self_assessment_section(section)
          click_button 'Submit Assessment'
          expect(page).to_not have_content "#{locations.first.name} Self Assessment"
          expect(page).to_not have_content "#{locations.second.name} Self Assessment"
        end
      end
    end
  end
end
