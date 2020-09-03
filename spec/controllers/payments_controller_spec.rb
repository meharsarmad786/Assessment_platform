require 'rails_helper'

RSpec.describe PaymentsController do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation }
  let!(:assessment) { FactoryBot.create :assessment, organisation: organisation }

  let(:event_double) { {
    'type' => 'checkout.session.completed',
    'data' => {
      'object' => {
        'customer_email' => user.email
      }
    }
  } }

  before { organisation.update(owner: user) }

  context 'with a valid webhook' do
    before do
      allow(Stripe::Webhook).to receive(:construct_event).and_return(event_double)
    end

    it "changes the assessment's paid state" do
      expect {
        post :success_webhook
      }.to change {
        assessment.reload.current_state
      }.from('unpaid').to('setting_up')
    end

    it "returns an :ok" do
      post :success_webhook
      expect(response).to have_http_status(:ok)
    end
  end

  context 'with Stripe::Webhook.construct_event returning a ParseError' do
    before do
      allow(Stripe::Webhook).to receive(:construct_event).and_raise(JSON::ParserError)
    end

    it "doesn't change the assessment's paid state" do
      expect {
        post :success_webhook
      }.to_not change {
        assessment.reload.current_state
      }
    end

    it "returns an :bad_request" do
      post :success_webhook
      expect(response).to have_http_status(:bad_request)
    end
  end

  context 'with Stripe::Webhook.construct_event returning a Stripe::SignatureVerificationError' do
    before do
      allow(Stripe::Webhook)
        .to receive(:construct_event)
        .and_raise(Stripe::SignatureVerificationError.new('message', 'sig_header'))
    end

    it "doesn't change the assessment's paid state" do
      expect {
        post :success_webhook
      }.to_not change {
        assessment.reload.current_state
      }
    end

    it "returns an :bad_request" do
      post :success_webhook
      expect(response).to have_http_status(:bad_request)
    end
  end
end
