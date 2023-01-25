require 'rails_helper'

RSpec.describe 'Admin', type: :feature do
  let(:admin) { FactoryBot.create :admin, :previously_signed_in }
  let(:survey) { FactoryBot.create :survey }

  before do
    admin_sign_in_and_otp admin
  end

  it 'can create survey' do
    visit new_admins_survey_path

    expect(page).to have_content('New Survey:')
    expect(page).to_not have_button('Publish')
    fill_in('survey_name', with: 'New Survey')
    select('Employee Survey', from: 'survey_respondent_type')

    click_on('Save')

    expect(page.current_path).to eq(admins_survey_path(Survey.last))
    expect(page).to_not have_button('Add new tickbox question')
    expect(page).to_not have_button('Add new likert question')
    expect(Survey.last.draft?).to eq true
    expect(Survey.last.demographics_version).to eq 'v2'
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
    let!(:section) { create(:section, :tick, :employee, number: 1, survey: survey) }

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
