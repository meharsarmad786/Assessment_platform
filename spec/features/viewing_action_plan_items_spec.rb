require 'rails_helper'

############################################################################
## Note: If you are adding to theses tests, you should consider making a  ##
##       similar change in viewing_action_plan_items_as_a_rep_spec.rb to  ##
##       ensure the behaviour is consisent for reps _as well_ as owners.  ##
##       There is a ticket to combine these tests into some shared        ##
##       examples: https://www.pivotaltracker.com/story/show/180111266    ##
############################################################################

RSpec.describe 'Viewing action plan items', type: :feature, js: true do
  let!(:action_plan_item) { create :action_plan_item }
  let!(:action_plan_item_2) { create :action_plan_item }
  let(:user) { action_plan_item.organisation.owner }
  let!(:assessment) { create(:assessment, :employee_assessment_launched, organisation: action_plan_item.organisation) }

  context 'with a processed employee assessment' do
    before do
      assessment.transition_to! :employee_assessment_closed
      assessment.transition_to! :employee_assessment_processed

      sign_in_and_otp user
      visit '/action_plan'
    end

    it 'user can see action plan items' do
      expect(page).to have_text 'Your recommendations'
      expect(page).to have_text action_plan_item.title
      expect(page).not_to have_text action_plan_item_2.title
    end

    it "user can see an action plan item's description" do
      find('.summary-arrow').click
      expect(page).to have_text action_plan_item.description.to_plain_text
      expect(page).to have_text action_plan_item.notes
    end

    context 'with action plan items created by reps' do
      let!(:location) { create :location, :with_representative, assessment: assessment }
      let(:rep) { location.representative }
      let!(:reps_action_plan_item) do
        create :action_plan_item,
          organisation: action_plan_item.organisation,
          created_by: rep
      end

      it 'owners can view all action plan items for their org' do
        visit '/action_plan'
        expect(page).to have_text 'Your recommendations'
        expect(page).to have_text action_plan_item.title
        expect(page).to have_text reps_action_plan_item.title
        expect(page).not_to have_text action_plan_item_2.title
      end
    end
  end

  context 'without a processed employee assessment' do
    before do
      sign_in_and_otp user
      visit '/action_plan'
    end

    it 'cannot view an action plan' do
      expect(page).to have_content 'You must complete the assessment in order to view the action plan.'
      expect(page).to_not have_text 'Your recommendations'
      expect(page).to_not have_text action_plan_item.title
    end
  end

  context 'without any action plan items' do
    let(:organisation) { create :organisation, :complete_with_info }
    let(:user) { organisation.owner }
    let!(:assessment) { create(:assessment, :employee_assessment_launched, organisation: organisation) }

    before do
      assessment.transition_to! :employee_assessment_closed
      assessment.transition_to! :employee_assessment_processed

      sign_in_and_otp user
      visit '/action_plan'
    end

    it 'helpful message is visible' do
      expect(page).to have_text 'Currently there are no items in your action plan.'
      expect(page).to have_text 'You can add them in the employee results page.'
    end
  end
end
