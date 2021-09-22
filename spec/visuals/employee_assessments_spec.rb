require 'rails_helper'

RSpec.describe 'Employee assessments', :js, :visual, type: :feature do
  let!(:submission) { FactoryBot.create :submission, :employee }
  let(:email) { FFaker::Internet.email }
  let(:assessment) { create(:assessment, :employee_assessment_launched) }
  let(:organisation) { assessment.organisation }
  let!(:section) { FactoryBot.create(:section, :business_employee, :with_questions, number: 1) }
  let!(:section_2) { FactoryBot.create(:section, :business_employee, :with_questions, number: 2, survey: section.survey) }
  let!(:school_section) { FactoryBot.create :section, :school_employee, :with_questions, number: 1 }
  let!(:location) { create(:location, assessment: assessment) }
  let!(:department) { create(:department, assessment: assessment) }

  before do
    assessment.employee_survey = section.survey
    # We really want to visually test V2 demographics, not V1
    section.survey.update!(demographics_version: 1)

    token = MagicLink.for(email, organisation)
    visit employees_sign_in_path(token: token)
    click_link "Let's do this!"
  end

  scenario 'is visually consistent' do
    expect(page).to have_text('please choose your location')
    page.percy_snapshot page, name: 'When asked for location and department'
    select location.name, from: 'location'
    select department.name, from: 'department'
    click_button 'Start assessment'

    expect(page).to have_content section.questions.first.title
    page.percy_snapshot page, name: 'First employee section'

    # Complete section one
    complete_likert_section(section)
    click_button 'Continue'

    # Complete section two
    complete_likert_section(section_2)
    click_button 'Continue'

    expect(page).to have_content 'Before you finish...'
    page.percy_snapshot page, name: 'Asking for personal details'

    # Complete details
    choose 'employee_assessment_sex_man'
    choose 'employee_assessment_gender_matches_assignment_at_birth'
    choose 'employee_assessment_sexuality_lgbq'
    choose 'employee_assessment_ethnic_group_other_arab'
    choose 'employee_assessment_age_16_19'
    # Unfold disability
    choose 'employee_assessment_disability_yes'
    choose 'employee_assessment_religion_hindu'
    # Unfold parental status
    choose 'employee_assessment_parental_status_parent_or_guardian'
    choose 'employee_assessment_socio_economic_status_never_lower'

    click_button 'Confirm and submit assessment'
    expect(page).to have_content "Thank you,\nyou did it!"

    page.percy_snapshot page, name: 'Thank you page'
  end
end
