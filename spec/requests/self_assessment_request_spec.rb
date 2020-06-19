require 'rails_helper'

RSpec.describe "SelfAssessments", type: :request do

  describe "GET /show" do
    it "returns http success" do
      get "/self_assessment/show"
      expect(response).to have_http_status(:success)
    end
  end

end
