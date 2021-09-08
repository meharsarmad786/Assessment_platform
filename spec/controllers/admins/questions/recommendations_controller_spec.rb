require 'rails_helper'

RSpec.describe Admins::Questions::RecommendationsController do
  let!(:admin) { FactoryBot.create :admin }
  let(:question) { FactoryBot.create :question, :tick }
  let!(:recommendation) { FactoryBot.create :recommendation, question: question }

  describe 'when deleting recommendations' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    context 'if deleting a recommendation fails' do
      before do
        allow_any_instance_of(Recommendation).to receive(:destroy).and_return(false)
      end

      it 'adds a warning to flash alert' do
        delete :destroy, params: { id: recommendation.id, question_id: question.id }

        expect(flash[:alert]).to include "Couldn't delete recommendation."
      end
    end
  end
end
