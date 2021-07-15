require 'rails_helper'

RSpec.describe Admins::SurveysController do
  let!(:admin) { FactoryBot.create :admin }
  let!(:user) { FactoryBot.create :user }

  context "when an admin is signed in" do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    it "can load survey index" do
      get :index
      expect(response).to be_successful
    end
  end

  context "when not signed in" do
    before do
      sign_out admin
    end

    it "should not load survey index" do
      get :index

      expect(response).to redirect_to(new_admin_session_path)
    end
  end

  context "when a non admin user is signed in" do
    before do
      sign_in user
    end

    it "should not load survey index" do
      get :index

      expect(response).to redirect_to(new_admin_session_path)
    end
  end
end
