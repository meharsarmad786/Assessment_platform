require 'rails_helper'

RSpec.describe 'Viewing action plan items as a rep', type: :feature, js: true do
  let!(:action_plan_item) { create :action_plan_item }
  let!(:action_plan_item_2) { create :action_plan_item }
  let(:user) { action_plan_item.organisation.owner }
  let!(:assessment) { create(:assessment, :employee_assessment_launched, organisation: action_plan_item.organisation) }
  let!(:location) { create :location, :with_representative, assessment: assessment }
  let(:rep) { location.representative }

  context 'with a processed employee assessment' do
    before do
      assessment.transition_to! :employee_assessment_closed
      assessment.transition_to! :employee_assessment_processed

      rep.update(confirmed_at: Time.now)
      sign_in_and_otp rep
      visit '/action_plan'
    end

    context 'if a rep creates an action plan' do
      before do
        action_plan_item.update!(created_by: rep)
        visit '/action_plan'
      end

      it 'they can see the action plan item' do
        expect(page).to have_text action_plan_item.title
      end

      it "they can't see the action plan items they didn't create" do
        expect(page).not_to have_text action_plan_item_2.title
      end

      it "rep can see their action plan item's description" do
        find('.summary-arrow').click
        expect(page).to have_text action_plan_item.description.to_plain_text
        expect(page).to have_text action_plan_item.notes
      end
    end
  end

  context 'without a processed employee assessment' do
    before do
      rep.update(confirmed_at: Time.now)
      sign_in_and_otp rep
      visit '/action_plan'
    end

    it 'cannot view an action plan' do
      expect(page).to have_content 'You must complete the assessment in order to view the action plan.'
      expect(page).to_not have_text 'Your progress'
      expect(page).to_not have_text action_plan_item.title
    end
  end
end
