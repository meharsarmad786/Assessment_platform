require 'rails_helper'

RSpec.describe AssessmentSurvey, type: :model do
  let(:organisation) { create(:organisation) }
  let(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation}
  # let(:organisation_type) { create(:organisation_type) }
  # let(:respondent_type_employee) { create :respondent_type }
  # let(:respondent_type_rep) { create :respondent_type, :rep }
  # let(:survey_employee) { Survey.create(name: 'test', organisation_type: organisation_type, respondent_type: respondent_type_employee) }
  # let(:survey_rep) { Survey.create(name: 'test', organisation_type: organisation_type, respondent_type: respondent_type_rep) }

  it 'is valid' do
    expect(FactoryBot.build :assessment_survey).to be_valid
  end

  # it 'should have the same respondent_type as the survey' do
  #   invalid_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey_employee, respondent_type: respondent_type_rep)
  #   expect(invalid_respondent_type).not_to be_valid
  # end

  # it 'should have unique respondent types scoped to an assessment' do
  #   employee_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey_employee, respondent_type: respondent_type_employee)
  #   second_employee_respondent_type = AssessmentSurvey.new(assessment: assessment, survey: survey_employee, respondent_type: respondent_type_employee)
  #   rep_respondent_type = AssessmentSurvey.create(assessment: assessment, survey: survey_rep, respondent_type: respondent_type_rep)
  #   second_rep_respondent_type = AssessmentSurvey.new(assessment: assessment, survey: survey_rep, respondent_type: respondent_type_rep)

  #   expect(employee_respondent_type).to be_valid
  #   expect(rep_respondent_type).to be_valid
  #   expect(second_employee_respondent_type).not_to be_valid
  #   expect(second_rep_respondent_type).not_to be_valid
  # end
end
