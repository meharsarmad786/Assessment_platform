require 'rails_helper'

RSpec.describe MagicLink do
  include ActiveSupport::Testing::TimeHelpers 

  it 'returns a JWT' do
    expect(MagicLink.for('foo@bar.com')).to be_a(String)
  end

  it 'decodes a JWT' do
    code = MagicLink.for('foo@bar.com')
    expect(MagicLink.validate(code)).to eq('foo@bar.com')
  end

  it 'returns nil for an expired JWT' do
    code = travel(-1.day) do
      MagicLink.for('foo@bar.com')
    end
    expect(MagicLink.validate(code)).to be_nil
  end

end
