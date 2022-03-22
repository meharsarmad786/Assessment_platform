require 'rails_helper'

RSpec.describe Admins::OrganisationsController do
  let!(:admin) { create :admin }
  let!(:assessment) { create :assessment }
  let!(:organisation) { assessment.organisation }
  let!(:location) { create :location, :with_representative, assessment: assessment }
  let!(:representative) { location.representative }
  let!(:owner) { organisation.owner }

  context 'when an admin is signed in' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    describe '#index' do
      it 'can visit index page' do
        get :index

        expect(response).to be_successful
      end
    end

    describe '#edit' do
      it 'can visit edit page' do
        get :edit, params: { id: organisation.id }

        expect(response).to be_successful
      end
    end

    describe '#update' do
      context "when updating an organisations's owner" do
        it 'works' do
          patch :update, params: { id: organisation.id, organisation: { owner_id: representative.id } }

          expect(response).to redirect_to(admins_organisations_path)
          expect(flash[:notice]).to eq('Organisation was successfully updated.')
          expect(organisation.reload.owner).to eq(representative)
          expect(owner.reload.viewable_organisation).to eq(organisation)
        end

        it 'can return an error' do
          expect { patch :update, params: { id: organisation.id, organisation: { owner: nil } } }
            .to raise_error
          expect(organisation.reload.owner).to_not eq(nil)
        end
      end
    end
  end

  context 'when a non-admin user is signed in' do
    before do
      sign_in owner
      owner.update(last_otp_at: Time.now)
    end

    describe '#index' do
      it 'cannot visit index page' do
        get :index

        expect(response).to redirect_to new_admin_session_url
        expect(flash[:alert]).to eq('You need to sign in or sign up before continuing.')
      end
    end

    describe '#edit' do
      it 'cannot visit edit page' do
        get :edit, params: { id: organisation.id }

        expect(response).to redirect_to new_admin_session_url
        expect(flash[:alert]).to eq('You need to sign in or sign up before continuing.')
      end
    end

    describe '#update' do
      context "when updating an organisations's owner" do
        it 'does not work' do
          patch :update, params: { id: organisation.id, organisation: { owner_id: representative.id } }

          expect(response).to redirect_to new_admin_session_url
          expect(flash[:alert]).to eq('You need to sign in or sign up before continuing.')
          expect(organisation.reload.owner).to eq(owner)
          expect(owner.reload.viewable_organisation).to eq(nil)
        end
      end
    end
  end
end
