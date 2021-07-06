require 'rails_helper'

RSpec.describe AssessmentSurvey, type: :model do
  it 'is valid' do
    expect(FactoryBot.build :assessment_survey).to be_valid
  end
end
