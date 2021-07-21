require 'rails_helper'

RSpec.describe Survey, type: :model do
  it 'is valid' do
    new_survey = FactoryBot.build :survey
    expect(new_survey).to be_valid
    expect(new_survey.draft).to eq(true)
  end

  describe '#assign_types' do
    it 'sets correct types when business_sa' do
      survey = create(:survey, survey_type: 'business_sa')
      expect(survey.organisation_type).to eq 'business'
      expect(survey.respondent_type).to eq 'representative'
    end

    it 'sets correct types when business_ea' do
      survey = create(:survey, survey_type: 'school_ea')
      expect(survey.organisation_type).to eq 'school'
      expect(survey.respondent_type).to eq 'employee'
    end

    it 'sets correct types when business_ea' do
      survey = create(:survey, survey_type: 'business_sa')
      expect(survey.organisation_type).to eq 'business'
      expect(survey.respondent_type).to eq 'representative'
    end

    it 'sets correct types when business_ea' do
      survey = create(:survey, survey_type: 'school_ea')
      expect(survey.organisation_type).to eq 'school'
      expect(survey.respondent_type).to eq 'employee'
    end
  end
end
