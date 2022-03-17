require 'rails_helper'

RSpec.describe Admins::UsersController do
  let!(:admin) { create :admin }
  context 'when an admin is signed in' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    context 'if the user is a champion or a rep' do
      let!(:user) { create :user, :representative }

      it 'should send a 302 and send the email' do
        expect { post :resend_self_assessment_invite, params: { id: user.id } }
          .to change { ActionMailer::Base.deliveries.size }
          .by(1)
        expect(response).to redirect_to(admins_users_path)
      end
    end

    context 'if the user is neither a champion nor a rep' do
      let!(:user) { create :user }

      it 'returns a 4xx with a helpful flash message' do
        post :resend_self_assessment_invite, params: { id: user.id }
        expect(response).not_to be_successful
        message = <<~MESSAGE.strip
          You cannot perform this action for this user.
          Please ask Pixie labs to investigate user with id = #{user.id}.
        MESSAGE
        expect(flash[:alert]).to eq message
      end

      it 'does not send a new invite email' do
        expect { post :resend_self_assessment_invite, params: { id: user.id } }
          .not_to change { ActionMailer::Base.deliveries.size }
      end
    end

    context 'if an error is raised' do
      let!(:user) { create :user, :representative }

      it 'returns a 4xx with a helpful flash message' do
        post :resend_self_assessment_invite, params: { id: 'invalid_id' }
        expect(response).not_to be_successful
        message = <<~MESSAGE.strip
          Something went wrong. Please contact Pixie Labs.
          Please ask Pixie labs to investigate user with id = invalid_id.
        MESSAGE
        expect(flash[:alert]).to eq message
      end

      it 'does not send a new invite email' do
        expect { post :resend_self_assessment_invite, params: { id: 'invalid_id' } }
          .not_to change { ActionMailer::Base.deliveries.size }
      end
    end
  end
end
