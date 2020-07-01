require 'rails_helper'

RSpec.describe MagicLink do
  include ActiveSupport::Testing::TimeHelpers 

  let(:organisation) { create(:organisation) }

  it 'returns a JWT' do
    expect(MagicLink.for('foo@bar.com', organisation)).to be_a(String)
  end

  it 'decodes a JWT' do
    code = MagicLink.for('foo@bar.com', organisation)
    decoded = MagicLink.validate(code)
    expect(decoded['email']).to eq('foo@bar.com')
    expect(decoded['organisation_id']).to eq(organisation.id)
  end

  it 'returns nil for an expired JWT' do
    code = travel(-1.day) do
      MagicLink.for('foo@bar.com', organisation)
    end
    expect(MagicLink.validate(code)).to be_nil
  end

end
