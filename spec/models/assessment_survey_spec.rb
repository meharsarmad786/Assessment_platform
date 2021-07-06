require 'rails_helper'

RSpec.describe AssessmentSurvey, type: :model do
  let(:organisation) { create(:organisation) }
  let(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation}
  let(:organisation_type) { create(:organisation_type) }
  let(:respondent_type_employee) { create :respondent_type }
  let(:respondent_type_rep) { create :respondent_type, :rep }
  let(:survey) { Survey.create(name: 'test', organisation_type: organisation_type, respondent_type: respondent_type_employee) }

  it 'is valid' do
    expect(FactoryBot.build :assessment_survey).to be_valid
  end

  it 'should have the same respondent_type as the survey' do
    invalid_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey, respondent_type: respondent_type_rep)
    expect(invalid_respondent_type).not_to be_valid
  end
end
