require 'rails_helper'

RSpec.describe RespondentType, type: :model do
  it 'is valid' do
    expect(FactoryBot.build :respondent_type).to be_valid
  end
end
