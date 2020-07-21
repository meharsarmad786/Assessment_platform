require 'rails_helper'

RSpec.describe Assessments::SelfAssessmentResultsController do
  let!(:assessment) { FactoryBot.create :assessment }
  let(:user) { FactoryBot.create :user, :confirmed }

  it 'requires the user to be signed in as the owner of the organisation' do
    sign_in user
    get :index, params: { assessment_id: assessment.id }
    expect(flash[:alert]).to include "must be signed in as the owner of an organisation"
    expect(response).to redirect_to(root_path)
  end


  context "trying to view someone else's results" do
    let!(:assessment_2) { FactoryBot.create :assessment }

    it 'does not work' do
      sign_in assessment_2.organisation.owner
      expect {
        get :index, params: { assessment_id: assessment.id }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
