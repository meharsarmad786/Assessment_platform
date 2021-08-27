require 'rails_helper'

RSpec.describe Survey, type: :model do
  it 'is valid' do
    new_survey = FactoryBot.build :survey
    expect(new_survey).to be_valid
    expect(new_survey.draft).to eq(true)
  end

  context "an employee survey without a demographics_version" do
    it 'is not valid' do
      new_survey = FactoryBot.build :survey, :employee, demographics_version: nil
      expect(new_survey).not_to be_valid
    end
  end
end
