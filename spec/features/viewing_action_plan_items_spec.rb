require 'rails_helper'

RSpec.describe 'Viewing action plan items', type: :feature do
  let!(:action_plan_item) { create :action_plan_item }
  let!(:action_plan_item_2) { create :action_plan_item }
  let(:user) { action_plan_item.organisation.owner }
  let!(:assessment) { create(:assessment, :employee_assessment_launched, organisation: action_plan_item.organisation) }

  it 'user can see action plan items' do
    sign_in_and_otp user
    visit '/action_plan'

    expect(page).to have_text 'ActionPlanItem#index'
    expect(page).to have_text action_plan_item.title
    expect(page).not_to have_text action_plan_item_2.title
  end
end