require 'rails_helper'

RSpec.describe Admins::AssessmentsController do
  let!(:admin) { FactoryBot.create :admin }
  let!(:user) { FactoryBot.create :user }
  let!(:assessment) { create :assessment }

  context 'when an admin is signed in' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    context 'when an assessment is unpaid' do
      it 'can skip payment' do
        expect { post :skip_payment, params: { id: assessment.id } }
          .to change { assessment.current_state }.from('unpaid').to('setting_up')
        expect(response).to redirect_to(admins_users_path)
        expect(flash.notice).to eq('Assessment successfully pushed through payment.')
      end

      it 'updates multi academy trusts when skipping payment' do
        organisation = assessment.organisation
        organisation.update!(permitted_domains: 'original.com', organisation_type: 'school', school_type: 'multi_academy_trust')

        expect { post :skip_payment, params: { id: assessment.id } }
          .to change { organisation.reload.has_locations }.from(false).to(true)
        expect(response).to redirect_to(admins_users_path)
        expect(flash.notice).to eq('Assessment successfully pushed through payment.')
      end
    end

    context 'when an assessment is already paid' do
      before do
        assessment.transition_to! :setting_up
      end

      it 'can skip payment' do
        expect { post :skip_payment, params: { id: assessment.id } }
          .not_to change { assessment.current_state }
        expect(response).to redirect_to(admins_users_path)
        expect(flash.alert).to eq('This assessment has already been paid for.')
      end
    end
  end

  context 'when not signed in' do
    before do
      sign_out admin
    end

    it 'should not be allowed to skip payment' do
      post :skip_payment, params: { id: assessment.id }

      expect(response).to redirect_to(new_admin_session_path)
    end
  end

  context 'when a non admin user is signed in' do
    before do
      sign_in user
    end

    it 'should not be allowed to skip payment' do
      post :skip_payment, params: { id: assessment.id }

      expect(response).to redirect_to(new_admin_session_path)
    end
  end
end
