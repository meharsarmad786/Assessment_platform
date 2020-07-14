require 'rails_helper'

RSpec.describe AssessmentsController do
  let!(:user) { FactoryBot.create :user, :confirmed }

  before do
    sign_in user
  end

  context 'creating an assessment' do
    context 'when an assessment in setup state already exists' do
      let!(:assessment) { FactoryBot.create :assessment }

      before do
        assessment.organisation.update!(owner: user)
      end

      it 'does not create two assessments' do
        expect {
          post :create
        }.to change { Assessment.count }.by(0)
      end
    end
  end

  context 'with locations' do
    let!(:assessment) { FactoryBot.create :assessment }

    before do
      assessment.organisation.update!(owner: user)
    end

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
