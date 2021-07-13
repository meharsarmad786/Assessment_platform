require 'rails_helper'

RSpec.describe 'Self assessments', :js, :visual, type: :feature do
  let!(:school_section) { FactoryBot.create(:section, :school_representative, :with_questions, number: 1)}
  let!(:section) { FactoryBot.create(:section, :business_representative, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :business_representative, :with_questions, number: 2)}
  let(:user) { FactoryBot.create :user, :confirmed }
  let(:organisation) { FactoryBot.create :organisation, :complete_with_info, owner: user }
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }

  before do
    assessment.update(organisation: organisation)
    sign_in user
    visit '/'
  end

  scenario 'for a school' do
    organisation.update(organisation_type: :school)
    AssessmentSurvey.create(survey: school_section.survey, assessment: assessment, respondent_type: :representative)
    visit '/'
    click_link 'Complete Self Assessment'
    expect(page).to have_content "Setting\nSelf Assessment"
    Percy.snapshot page, name: 'A school self assessment section'
  end

  scenario 'for a business' do
    AssessmentSurvey.create(survey: section.survey, assessment: assessment, respondent_type: :representative)
    click_link 'Complete Self Assessment'
    expect(page).to have_content "Employer\nSelf Assessment"
    Percy.snapshot page, name: 'An organisation self assessment section'
  end

end
