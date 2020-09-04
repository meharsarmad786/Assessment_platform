require 'rails_helper'

RSpec.describe Assessments::RepresentativesController do
  let(:assessment) { FactoryBot.create :assessment, :setting_up }
  let(:user) { assessment.organisation.owner }
  let!(:location) { FactoryBot.create :location, organisation: assessment.organisation }

  before do
    user.update!(confirmed_at: Time.now)
    sign_in user
  end

  it "errors if the user did not choose whether to add reps" do
    post :create, params: {
      assessment_id: assessment.id,
      locations: {}
    }
    expect(flash[:alert]).to include("Please choose whether you would like to add representatives to help fill out your Self Assessment")
  end

end
