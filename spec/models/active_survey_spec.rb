require 'rails_helper'

RSpec.describe ActiveSurvey, type: :model do
  let!(:survey) { FactoryBot.create(:survey, :employee) }
  let!(:different_survey) { FactoryBot.create(:survey, :representative) }

  let!(:active_survey) { ActiveSurvey.create(survey: survey, organisation_type: :school, respondent_type: :employee) }

  let(:duplicate) { ActiveSurvey.new(survey: survey, respondent_type: survey.respondent_type, organisation_type: survey.organisation_type) }
  let(:different_respondent_type) { ActiveSurvey.new(survey: different_survey, organisation_type: different_survey.organisation_type, respondent_type: different_survey.respondent_type) }
  let(:invalid_respondent_type) { ActiveSurvey.new(survey: survey, organisation_type: survey.organisation_type, respondent_type: :representative) }

  it "can only have one of each respondent/organisation combination" do
    expect(different_respondent_type).to be_valid
    expect(duplicate).not_to be_valid
    expect(duplicate.errors.full_messages).to eq(["Respondent type has already been taken", "Organisation type has already been taken"])
  end

  it "should match the survey respondent_type" do
    expect(invalid_respondent_type).not_to be_valid
    expect(invalid_respondent_type.errors.full_messages).to eq(["Respondent type respondent_type must match the surveys respondent_type"])
  end
end
