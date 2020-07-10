require 'rails_helper'

RSpec.describe AssessmentsController do
  let(:assessment) { FactoryBot.create :assessment }
  let(:user) { assessment.organisation.owner }
  let!(:location) { FactoryBot.create :location, :with_temp_rep, organisation: assessment.organisation }

  before do
    user.update!(confirmed_at: Time.now)
    sign_in user
  end

  context 'launching an assessment' do
    it "creates the reps" do
      expect {
        post :launch, params: { id: assessment.id }
      }.to change{ User.count }.by(1)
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
