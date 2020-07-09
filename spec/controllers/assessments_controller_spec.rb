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
end
