require 'rails_helper'

RSpec.describe RespondentType, type: :model do
  it 'is valid' do
    expect(FactoryBot.build :respondent_type).to be_valid
  end

  it 'is not valid' do
    invalid_respondent_type = RespondentType.new
    expect(invalid_respondent_type).not_to be_valid
  end
end
