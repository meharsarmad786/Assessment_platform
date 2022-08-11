require 'rails_helper'

RSpec.describe SendMixpanelEventWorker do
  # need to fix stubbing
  it 'sends a request to the Mixpanel API' do
    req = stub_request(:post, 'https://api.mixpanel.com/track')
      .to_return(status: 200, body: '{"status": 1}', headers: {})

    SendMixpanelEventWorker.new.perform(:event, { foo: :bar }.to_json)

    expect(req).to have_been_requested
  end
end
