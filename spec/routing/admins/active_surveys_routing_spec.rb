require "rails_helper"

RSpec.describe Admins::ActiveSurveysController, type: :routing do
  describe "routing" do
    it "routes to #index" do
      expect(get: "admins/active_surveys").to route_to("admins/active_surveys#index")
    end

    it "routes to #update via PUT" do
      expect(put: "admins/active_surveys/1").to route_to("admins/active_surveys#update", id: "1")
    end

    it "routes to #update via PATCH" do
      expect(patch: "admins/active_surveys/1").to route_to("admins/active_surveys#update", id: "1")
    end
  end
end
