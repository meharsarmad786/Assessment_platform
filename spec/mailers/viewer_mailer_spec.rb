require 'rails_helper'

RSpec.describe ViewerMailer, type: :mailer do
  let!(:org) { create :organisation }
  let!(:user) { create :user }
  let(:email) { ViewerMailer.invite(user.id, org.id, token) }

  shared_examples 'success' do
    it 'works' do
      expect { email.deliver_now }.to change {
        ActionMailer::Base.deliveries.size
      }.by 1
    end
  end

  describe '#invite' do
    context 'with no token' do
      let(:token) { nil }
      it_behaves_like 'success'
    end

    context 'with a token' do
      let(:token) { 'token' }
      it_behaves_like 'success'
    end
  end
end
