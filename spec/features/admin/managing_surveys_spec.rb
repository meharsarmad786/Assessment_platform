require 'rails_helper'

RSpec.describe 'Admin', type: :feature do
  let(:admin) { FactoryBot.create :admin, :previously_signed_in }
  let(:staff_survey) { FactoryBot.create :survey, :employee }
  let(:student_survey) { FactoryBot.create :survey, :student }
  let(:self_assessment) { FactoryBot.create :survey, :representative }

  before do
    admin_sign_in_and_otp admin
  end

  it 'can create self assessment' do
    visit new_admins_survey_path

    expect(page).to have_content('New Survey:')
    expect(page).to_not have_button('Publish')
    fill_in('survey_name', with: 'New Survey')
    select('Self Assessment', from: 'survey_respondent_type')

    click_on('Save')

    expect(page.current_path).to eq(admins_survey_path(Survey.last))
    expect(Survey.last.draft?).to eq true
    expect(Survey.last.demographics_version).to be_nil

    click_on('Add new section')
    fill_in('section_title', with: 'New Section')
    fill_in('section_lead', with: 'New Lead')
    fill_in('section_number', with: '1')

    click_on('Save')

    expect(page).to have_link('Add new progress question')
    expect(page).to have_link('Add new tickbox question')
    expect(page).to_not have_link('Add new likert question')
  end

  it 'can create staff survey' do
    visit new_admins_survey_path

    expect(page).to have_content('New Survey:')
    expect(page).to_not have_button('Publish')
    fill_in('survey_name', with: 'New Survey')
    select('Staff Survey', from: 'survey_respondent_type')

    click_on('Save')

    expect(page.current_path).to eq(admins_survey_path(Survey.last))
    expect(Survey.last.draft?).to eq true
    expect(Survey.last.demographics_version).to eq 'v2'

    click_on('Add new section')
    fill_in('section_title', with: 'New Section')
    fill_in('section_lead', with: 'New Lead')
    fill_in('section_number', with: '1')

    click_on('Save')

    expect(page).to_not have_link('Add new progress question')
    expect(page).to have_link('Add new tickbox question')
    expect(page).to have_link('Add new likert question')
  end

  it 'can create student survey' do
    visit new_admins_survey_path

    expect(page).to have_content('New Survey:')
    expect(page).to_not have_button('Publish')
    fill_in('survey_name', with: 'New Survey')
    select('Student Survey', from: 'survey_respondent_type')

    click_on('Save')

    expect(page.current_path).to eq(admins_survey_path(Survey.last))
    expect(Survey.last.draft?).to eq true
    expect(Survey.last.demographics_version).to be_nil

    click_on('Add new section')
    fill_in('section_title', with: 'New Section')
    fill_in('section_lead', with: 'New Lead')
    fill_in('section_number', with: '1')

    click_on('Save')

    expect(page).to_not have_link('Add new progress question')
    expect(page).to have_link('Add new tickbox question')
    expect(page).to have_link('Add new likert question')
  end

  context 'staff survey with a section' do
    let!(:section) { create(:section, survey: staff_survey) }
    it 'can delete section' do
      visit admins_survey_path(staff_survey)
      expect(page).to have_text(section.title)
      click_link 'Delete'

      expect(page).to have_text('Section deleted')
      expect(page).to_not have_text(section.title)
    end
  end

  context 'student survey with a section' do
    let!(:section) { create(:section, survey: student_survey) }
    it 'can delete section' do
      visit admins_survey_path(student_survey)
      expect(page).to have_text(section.title)
      click_link 'Delete'

      expect(page).to have_text('Section deleted')
      expect(page).to_not have_text(section.title)
    end
  end

  context 'self assessment with a section' do
    let!(:section) { create(:section, survey: self_assessment) }
    it 'can delete section' do
      visit admins_survey_path(self_assessment)
      expect(page).to have_text(section.title)
      click_link 'Delete'

      expect(page).to have_text('Section deleted')
      expect(page).to_not have_text(section.title)
    end
  end

  context 'when a survey is complete with sections and questions' do
    let!(:section) { create(:section, :tick, :employee, number: 1, survey: staff_survey) }

    it 'can publish a valid survey' do
      visit edit_admins_survey_path(staff_survey)

      click_on('Publish')

      expect(page.current_path).to eq(admins_survey_path(staff_survey))
      expect(Survey.last.draft?).to eq false
    end
  end

  it 'doesnt publish a survey if its not complete' do
    visit edit_admins_survey_path(staff_survey)

    click_on('Publish')

    expect(page.current_path).to eq(edit_admins_survey_path(staff_survey))
    expect(Survey.last.draft?).to eq true
  end
end
