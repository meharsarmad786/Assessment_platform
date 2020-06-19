require 'rails_helper'

RSpec.describe User, type: :model do
  it 'is valid' do
    expect(FactoryBot.build :user).to be_valid
  end

  it 'requires an email' do
    user = FactoryBot.build :user
    user.email = nil
    expect(user).to_not be_valid
  end
end
