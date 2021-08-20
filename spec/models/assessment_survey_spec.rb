require 'rails_helper'

RSpec.describe AssessmentSurvey, type: :model do
  let(:organisation) { create(:organisation) }
  let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation}
  let(:survey_employee) { FactoryBot.create :survey, :employee }
  let(:survey_rep) { FactoryBot.create :survey, :representative }

  it 'is valid' do
    expect(FactoryBot.build :assessment_survey).to be_valid
  end

  it 'should have the same respondent_type as the survey' do
    # Clear off auto-created ones
    AssessmentSurvey.delete_all

    invalid_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey_employee, respondent_type: :representative)
    expect(invalid_respondent_type).not_to be_valid
  end

  it 'should have unique respondent types scoped to an assessment' do
    # Clear off auto-created ones
    AssessmentSurvey.delete_all

    employee_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey_employee, respondent_type: :employee)
    second_employee_respondent_type = AssessmentSurvey.new(assessment: assessment, survey: survey_employee, respondent_type: :employee)
    rep_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey_rep, respondent_type: :representative)
    second_rep_respondent_type = AssessmentSurvey.new(assessment: assessment, survey: survey_rep, respondent_type: :representative)

    expect(employee_respondent_type).to be_valid
    expect(rep_respondent_type).to be_valid
    expect(second_employee_respondent_type).not_to be_valid
    expect(second_rep_respondent_type).not_to be_valid
  end
end
