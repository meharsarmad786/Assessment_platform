require 'rails_helper'

RSpec.describe 'Employee assessments', :js, :visual, type: :feature do
  let!(:submission) { FactoryBot.create :submission, :employee }
  let(:email) { FFaker::Internet.email }
  let(:assessment) { create(:assessment, :employee_assessment_launched) }
  let(:organisation) { assessment.organisation }
  let!(:section) { FactoryBot.create(:section, :business_employee, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :business_employee, :with_questions, number: 2, survey: section.survey)}
  let!(:school_section) { FactoryBot.create :section, :school_employee, :with_questions, number: 1 }
  let!(:location) { create(:location, organisation: organisation) }
  let!(:department) { create(:department, organisation: organisation) }

  before do
    assessment.employee_survey = section.survey
    token = MagicLink.for(email, organisation)
    visit employees_sign_in_path(token: token)
    click_link "Let's do this!"
  end

  scenario 'is visually consistent' do
    expect(page).to have_text('please choose your location')
    Percy.snapshot page, name: 'When asked for location and department'
    select location.name, from: 'location'
    select department.name, from: 'department'
    click_button 'Start assessment'

    expect(page).to have_content section.questions.first.title
    Percy.snapshot page, name: 'First employee section'

    # Complete section one
    complete_likert_section(section)
    click_button 'Continue'

    # Complete section two
    complete_likert_section(section_2)
    click_button 'Continue'

    expect(page).to have_content 'Before you finish...'
    Percy.snapshot page, name: 'Asking for personal details'

    # Complete details
    choose 'employee_assessment_sex_male'
    choose 'employee_assessment_gender_man'
    click_on 'White'
    choose 'employee_assessment_ethnic_group_white_british'
    choose 'employee_assessment_sexuality_lgbtq'
    choose 'employee_assessment_religion_hindu'
    choose 'employee_assessment_parental_status_carer'
    choose 'employee_assessment_disability_no'
    choose 'employee_assessment_belief_in_equal_opportunities_yes'

    click_button 'Confirm and submit assessment'
    expect(page).to have_content "Thank you,\nyou did it!"

    Percy.snapshot page, name: 'Thank you page'
  end


end
