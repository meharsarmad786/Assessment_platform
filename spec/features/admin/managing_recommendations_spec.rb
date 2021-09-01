require 'rails_helper'

RSpec.describe "When managing recommendations", type: :feature do
  let(:admin) { create :admin, :previously_signed_in }
  let(:question) { create :question, :likert }
  before { admin_sign_in_and_otp admin }

  describe 'creating new recommendation' do
    it 'can create new recommendation' do
      visit new_admins_question_recommendation_path(question)
      fill_in "recommendation_title", with: "Recommendation title"
      fill_in "recommendation_body", with: "Recommendation body"
      select 'Education', from: "recommendation_category"
      click_button "commit"
    end
  end
end