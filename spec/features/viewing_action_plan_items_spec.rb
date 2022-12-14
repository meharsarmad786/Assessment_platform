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

    context 'marking action plans as in progress' do
      before do
        action_plan_item.update!(completed: true)
        visit '/action_plan?active_tab=1'
        expect(page).to have_text action_plan_item.title
        find('.summary-arrow').click
      end

      it 'can mark as incomplete' do
        click_button("#{action_plan_item.id}-mark-incomplete")
        expect(page).to have_text 'Item updated'
        expect(action_plan_item.reload.completed).to be false
      end

      it 'tracks a a change in action plan state with Mixpanel' do
        $tracker_log = []

        expect {
          click_button("#{action_plan_item.id}-mark-incomplete")
          expect(page).to have_text 'Item updated'
        }.to change {
          $tracker_log.length
        }.by 3
      end

      it 'sends an event to Mixpanel with the correct data' do
        # give action plan item a due date to test format
        action_plan_item.update(due_date: Date.tomorrow)
        # mark as incomplete
        click_button("#{action_plan_item.id}-mark-incomplete")
        # wait for response
        expect(page).to have_text 'Item updated'

        # Check the event and its properties are correct
        parsed_event_message = parse_mixpanel_message(:event)
        expect(parsed_event_message['data']['event']).to eq('Change action plan item state')
        expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
        expect(parsed_event_message['data']['properties'].dig('Deadline')).to eq(action_plan_item.due_date.strftime('%Y-%m-%d'))
        expect(parsed_event_message['data']['properties'].dig('Priority level')).to eq(action_plan_item.severity.humanize)
        expect(parsed_event_message['data']['properties'].dig('Category')).to eq(action_plan_item.category.humanize)
        expect(parsed_event_message['data']['properties'].dig('Notes')).to eq(true)
        expect(parsed_event_message['data']['properties'].dig('Item type')).to eq('Custom')
        expect(parsed_event_message['data']['properties'].dig('Item state')).to eq('Incomplete')
        expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
        expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)

        # Check whether profile properties are correct
        # 1. Check first item completed - (set_once)
        parsed_profile_message = parse_mixpanel_message(:profile_update, '$set_once')
        expect(parsed_profile_message.dig('data', '$set_once', 'First item completed')).to be_nil

        # 2. Check number of items completed - (decrement)
        parsed_profile_message = parse_mixpanel_message(:profile_update, '$add')
        expect(parsed_profile_message['data']['$add'].dig('Number of items completed')).to eq(-1)

        # 3. Check the rest of people properties - (set)
        parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set"')
        parsed_profile_message_details = parsed_profile_message['data']['$set']
        expect(parsed_profile_message_details.dig('Last item completed')).to be_nil
        expect(parsed_profile_message_details.dig('User role')).to eq('Owner')
      end
    end

    context 'marking action plan items as done' do
      before do
        find('.summary-arrow').click
      end

      it 'can mark as complete' do
        expect(page).to have_text action_plan_item.title
        click_button("#{action_plan_item.id}-mark-completed")
        expect(page).to have_text 'Item updated'
        expect(action_plan_item.reload.completed).to be true
      end

      it 'tracks change action plan item state change event with Mixpanel' do
        $tracker_log = []

        expect {
          click_button("#{action_plan_item.id}-mark-completed")
          expect(page).to have_text 'Item updated'
        }.to change {
          $tracker_log.length
        }.by 4
      end

      it 'sends an event to Mixpanel with the correct data' do
        # give action plan item a due date to test format
        action_plan_item.update(due_date: Date.tomorrow)
        # mark as completed
        click_button("#{action_plan_item.id}-mark-completed")
        # wait for response
        expect(page).to have_text 'Item updated'

        # Check the event and its properties are correct
        parsed_event_message = parse_mixpanel_message(:event)
        expect(parsed_event_message['data']['event']).to eq('Change action plan item state')
        expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{user.id}")
        expect(parsed_event_message['data']['properties'].dig('Deadline')).to eq(action_plan_item.due_date.strftime('%Y-%m-%d'))
        expect(parsed_event_message['data']['properties'].dig('Priority level')).to eq(action_plan_item.severity.humanize)
        expect(parsed_event_message['data']['properties'].dig('Category')).to eq(action_plan_item.category.humanize)
        expect(parsed_event_message['data']['properties'].dig('Notes')).to eq(true)
        expect(parsed_event_message['data']['properties'].dig('Item type')).to eq('Custom')
        expect(parsed_event_message['data']['properties'].dig('Item state')).to eq('Complete')
        expect(parsed_event_message['data']['properties'].dig('Organisation name')).to eq(user.organisation.name)
        expect(parsed_event_message['data']['properties'].dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)

        # Check whether profile properties are correct
        # 1. Check first item completed - (set_once)
        parsed_profile_message = parse_mixpanel_message(:profile_update, '$set_once')
        expect(parsed_profile_message['data']['$set_once'].dig('First item completed').to_date).to eq(Date.current)

        # 2. Check number of items completed - (increment)
        parsed_profile_message = parse_mixpanel_message(:profile_update, '$add')
        expect(parsed_profile_message['data']['$add'].dig('Number of items completed')).to eq(1)

        # 3. Check the rest of people properties - (set)
        parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set"')
        parsed_profile_message_details = parsed_profile_message['data']['$set']
        expect(parsed_profile_message_details.dig('Last item completed').to_date).to eq(Date.current)
        expect(parsed_profile_message_details.dig('User role')).to eq('Owner')
      end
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
    let(:organisation) { create :organisation, :school, :complete_with_info2 }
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
      expect(page).to have_text 'You can add them in the staff results page.'
    end
  end
end
