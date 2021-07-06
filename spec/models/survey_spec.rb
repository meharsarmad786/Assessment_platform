require 'rails_helper'

RSpec.describe Survey, type: :model do
  it 'is valid' do
    new_survey = FactoryBot.build :survey
    expect(new_survey).to be_valid
    expect(new_survey.live).to eq(false)
  end
end
