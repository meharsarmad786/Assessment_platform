require 'rails_helper'

RSpec.describe AssessmentsController do
  let!(:assessment) { FactoryBot.create :assessment }
  let!(:user) { assessment.organisation.owner }

  before do
    sign_in user
  end

  context '#update' do
    before do
      allow_any_instance_of(Organisation).to receive(:valid?).and_return false
    end

    it 'shows an error when something goes wrong' do
      patch :update, params: { id: assessment.id, organisation: {has_locations: false, has_departments: false} }
      expect(flash.now[:alert]).to include('Something went wrong')
    end

  end

  context 'with locations' do
    let!(:location) { FactoryBot.create :location, :with_temp_rep, organisation: assessment.organisation }

    context 'launching an assessment' do
      it "creates the reps" do
        expect {
          post :launch, params: { id: assessment.id }
        }.to change{ User.count }.by(1)
      end

      it 'sends the rep an email' do
        expect {
          post :launch, params: { id: assessment.id }
        }.to change{ ActionMailer::Base.deliveries.size }.by(1)
      end

      context 'if the rep is the organisation owner' do
        before do
          location.update!(temp_representative_email: user.email)
        end

        it 'does not send an email' do
          expect {
            post :launch, params: { id: assessment.id }
          }.to change{ ActionMailer::Base.deliveries.size }.by(0)
        end
      end
    end

    context 'if something goes wrong saving locations' do
      before do
        allow_any_instance_of(Location).
          to receive(:update!).
          and_raise(ActiveRecord::RecordInvalid)
      end

      it 'shows an error' do
        post :launch, params: { id: assessment.id }
        expect(flash.now[:alert]).to include('something went wrong')
      end
    end
  end
end
