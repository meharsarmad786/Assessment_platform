require 'rails_helper'

RSpec.describe Student, type: :model do
  it 'is valid' do
    new_student = FactoryBot.build :student
    expect(new_student).to be_valid
  end
end
