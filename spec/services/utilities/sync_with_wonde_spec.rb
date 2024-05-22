require 'rails_helper'

RSpec.describe Utilities::SyncWithWonde, type: :service do
  subject { described_class.new(params, organisation) }

  let(:organisation) { create(:organisation) }

  describe '#call' do
    context 'when the response is successful' do
      let(:params) { { wonde_id: '123', wonde_enabled: true } }
      let(:response) do
        {
          'data' => {
            'la_code' => '808',
            'address' => {
              'address_postcode' => 'SW1A 1AA'
            }
          }
        }
      end

      before do
        stub_request(:get, 'https://api.wonde.com/v1.0/schools/123').to_return_json(
          status: 200,
          body: response,
        )
      end

      it 'updates the organisation with the wonde data' do
        expect(organisation).to receive(:update!).with(
          wonde_id: '123',
          wonde_enabled: true,
          postcode: 'SW1A 1AA',
          local_authority_code: '808',
        )

        subject.call
      end

      it 'returns a success hash' do
        expect(subject.call).to eq({ success: true, message: 'Organisation was successfully synced with Wonde.' })
      end
    end

    shared_examples 'a failed response' do |status_code, error_message|
      let(:params) { { wonde_id: '123', wonde_enabled: true } }
      let(:response) do
        {
          'body' => error_message
        }
      end

      before do
        stub_request(:get, 'https://api.wonde.com/v1.0/schools/123').to_return_json(
          status: status_code,
          body: response,
        )
      end

      it 'does not update the organisation' do
        expect(organisation).not_to receive(:update)

        subject.call
      end

      it 'returns a user friendly error message in the error hash' do
        expect(subject.call).to eq(
          {
            success: false,
            message: "Sync unsuccessful : #{error_message}"
          },
        )
      end

      it 'logs the error' do
        expect(Rails.logger).to receive(:error).with("Error: #{status_code} - {\"body\":\"#{error_message}\"}")

        subject.call
      end
    end

    Utilities::SyncWithWonde::ERROR_MESSAGES.each do |status_code, error_message|
      context "when the response is not successful with status code #{status_code}" do
        it_behaves_like 'a failed response', status_code, error_message
      end
    end
  end
end
