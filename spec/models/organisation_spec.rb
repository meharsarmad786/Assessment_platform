require 'rails_helper'

RSpec.describe Organisation, type: :model do
  it 'is valid' do
    new_organisation = FactoryBot.build :organisation
    expect(new_organisation).to be_valid
  end

  context 'with student surveys enabled' do
    it 'is valid' do
      new_organisation = FactoryBot.build :organisation, :with_student_surveys_enabled
      expect(new_organisation).to be_valid
    end
  end
end
