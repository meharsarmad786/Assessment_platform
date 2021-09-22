require 'rails_helper'

RSpec.describe 'Viewing action plan items', type: :feature, js: true do
  let!(:action_plan_item) { create :action_plan_item }
  let!(:action_plan_item_2) { create :action_plan_item }
  let(:user) { action_plan_item.organisation.owner }
  let!(:assessment) { create(:assessment, :employee_assessment_launched, organisation: action_plan_item.organisation) }

  before do
    sign_in_and_otp user
    visit '/action_plan'
  end

  it 'user can see action plan items' do
    expect(page).to have_text 'Your progress'
    expect(page).to have_text action_plan_item.title
    expect(page).not_to have_text action_plan_item_2.title
  end

  it "user can see an action plan item's description" do
    find('.summary-arrow').click
    expect(page).to have_text action_plan_item.description.to_plain_text
    expect(page).to have_text action_plan_item.notes
  end
end
