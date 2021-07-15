require "rails_helper"

RSpec.describe Admins::SurveysController, type: :routing do
  describe "routing" do
    it "routes to #index" do
      expect(get: "admins/surveys").to route_to("admins/surveys#index")
    end
  end
end
