require 'rails_helper'

RSpec.describe Admins::UsersController do
  let!(:admin) { create :admin }
  let!(:user) { create :user, :confirmed }

  context 'when an admin is signed in' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    describe '#edit' do
      it 'can visit edit page' do
        get :edit, params: { id: user.id }
        expect(response).to be_successful
      end
    end

    describe '#update' do
      context "when updating a user's email" do
        it 'works' do
          patch :update, params: { id: user.id, user: { email: 'testing_update@example.com' } }
          expect(response).to redirect_to(admins_users_path)
          expect(flash[:notice]).to eq('User was successfully updated.')
          expect(user.reload.email).to eq('testing_update@example.com')
        end

        it 'can return an error' do
          patch :update, params: { id: user.id, user: { email: '' } }

          expect(response).to have_http_status(:unprocessable_entity)
          expect(user.reload.email).to_not eq('')
        end

        it 'triggers the send reset password instructions email' do
          expect { patch :update, params: { id: user.id, user: { email: 'testing_update@example.com' } } }
            .to change { ActionMailer::Base.deliveries.size }
            .by(1)

          last_email = ActionMailer::Base.deliveries.last

          expect(last_email.subject).to eq('Reset password instructions')
          expect(last_email.to).to include('testing_update@example.com')
        end

        it "resets the user's 2FA" do
          expect { patch :update, params: { id: user.id, user: { email: 'testing_update@example.com' } } }
            .to change { user.reload.last_otp_at }
            .to(nil)
        end

        it "resets the user's password" do
          original_password = 'originalpassword123!!!'
          user.update!(password: original_password)

          # testing a password has changed with devise and rspec is broken
          # when you step through you can see it working. This odd syntax does the trick though.
          # https://stackoverflow.com/a/39188026/16290881
          expect(user.reload.valid_password?(original_password)).to eq(true)

          patch :update, params: { id: user.id, user: { email: 'testing_update@example.com' } }

          expect(user.reload.valid_password?(original_password)).to eq(false)
        end
      end
    end

    describe '#resend_self_assessment' do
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
end
