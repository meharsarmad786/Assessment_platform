require "rails_helper"

RSpec.describe Admins::ActiveSurveysController, type: :routing do
  describe "routing" do
    it "routes to #index" do
      expect(get: "admins/active_surveys").to route_to("admins/active_surveys#index")
    end

    it "routes to #update_all via PATCH" do
      expect(patch: "admins/active_surveys/update_all").to route_to("admins/active_surveys#update_all")
    end
  end
end
