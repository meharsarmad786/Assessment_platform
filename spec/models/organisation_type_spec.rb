require 'rails_helper'

RSpec.describe OrganisationType, type: :model do
  it 'is valid' do
    expect(FactoryBot.build :organisation_type).to be_valid
  end

  it 'is not valid' do
    invalid_organisation_type = OrganisationType.new
    expect(invalid_organisation_type).not_to be_valid
  end
end
