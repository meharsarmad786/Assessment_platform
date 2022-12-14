require 'rails_helper'

RSpec.describe 'Admin', type: :feature do
  let(:admin) { FactoryBot.create :admin, :previously_signed_in }
  let(:survey) { FactoryBot.create :survey, organisation_type: 'school' }

  before do
    admin_sign_in_and_otp admin
  end

  it 'can create survey' do
    visit new_admins_survey_path

    expect(page).to have_content('New Survey:')
    expect(page).to_not have_button('Publish')
    fill_in('survey_name', with: 'New Survey')
    select('Education', from: 'survey_organisation_type')
    select('Employee Assessment', from: 'survey_respondent_type')
    select('V1', from: 'survey_demographics_version')

    click_on('Save')

    expect(page.current_path).to eq(admins_survey_path(Survey.last))
    expect(Survey.last.draft?).to eq true
  end

  context 'with a section' do
    let!(:section) { create(:section, survey: survey) }
    it 'can delete it' do
      visit admins_survey_path(survey)
      expect(page).to have_text(section.title)
      click_link 'Delete'

      expect(page).to have_text('Section deleted')
      expect(page).to_not have_text(section.title)
    end
  end

  context 'when a survey is complete with sections and questions' do
    let!(:section) { create(:section, :tick, :school_employee, number: 1, survey: survey) }

    it 'can publish a valid survey' do
      visit edit_admins_survey_path(survey)

      click_on('Publish')

      expect(page.current_path).to eq(admins_survey_path(survey))
      expect(Survey.last.draft?).to eq false
    end
  end

  it 'doesnt publish a survey if its not complete' do
    visit edit_admins_survey_path(survey)

    click_on('Publish')

    expect(page.current_path).to eq(edit_admins_survey_path(survey))
    expect(Survey.last.draft?).to eq true
  end
end
