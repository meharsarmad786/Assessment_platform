require 'rails_helper'

RSpec.describe 'Admin', type: :feature do
  let(:admin) { FactoryBot.create :admin, :peviously_signed_in }

  before do
    admin_sign_in_and_otp admin
    visit new_admins_survey_path
  end

  it 'can create and publish survey' do
    expect(page).to have_content('New Survey:')
    expect(page).to_not have_button('Publish')
    fill_in('survey_name', with: 'New Survey')
    select('Business', from: 'survey_organisation_type')
    select('Employee Assessment', from: 'survey_respondent_type')

    click_on('Save')

    expect(page.current_path).to eq(edit_admins_survey_path(Survey.last))
    expect(Survey.last.draft?).to eq true
    expect(page).to have_button('Publish')

    click_on('Publish')
    
    expect(page.current_path).to eq(admins_surveys_path)
    expect(page).to have_content('New Survey')
    expect(Survey.last.draft?).to eq false
  end
end