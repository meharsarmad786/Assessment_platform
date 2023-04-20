require 'rails_helper'

############################################################################
## Note: If you are adding to theses tests, you should consider making a  ##
##       similar change in managing_action_plan_items_as_a_rep_spec.rb to ##
##       ensure the behaviour is consisent for reps _as well_ as owners.  ##
##       There is a ticket to combine these tests into some shared        ##
##       examples: https://www.pivotaltracker.com/story/show/180111266    ##
############################################################################

RSpec.feature 'When managing action plan items', type: :feature, js: true do
  let!(:notes) { 'Notes for the Action Plan Item' }
  let!(:organisation) { create(:organisation, :complete_with_info) }
  let(:rep_answer) { create(:answer, :progress) }
  let!(:assessment) { rep_answer.submission.assessment }
  let(:employee_answer) { create(:answer, :likert) }
  let!(:recommendation) { create :recommendation, question: employee_answer.question }

  before do
    assessment.update!(organisation: organisation)
    sign_in_and_otp organisation.owner
    complete_assessment(organisation, assessment, rep_answer, employee_answer)

    visit "/assessments/#{assessment.id}/survey_results/staff"
    el = find("#expand-section-#{employee_answer.question.section.number}-question-scores")
    page.scroll_to(el, :center)
    el.click
    el = find("#expand-#{employee_answer.question.id}")
    page.scroll_to(el, :center)
    el.click
    # wait for it to stop loading
    expect(page).not_to have_text 'Loading...'
  end

  context 'creating and adding an action plan item to the list' do
    it 'can be done from the employee results page' do
      # Open the modal
      click_button 'Add to plan'

      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'Low', from: 'action_plan_item[severity]'
        fill_in 'action_plan_item[notes]', with: notes
        click_button 'Add to plan'
        expect(page).not_to have_button 'Add to plan'
        expect(page).to have_button('Added to plan', disabled: true)
      end
      # Check that the modal has been removed from the DOM and the
      # button has been disabled.
      expect(page).not_to have_selector '.modal'
      expect(page).to have_button('Added to plan', disabled: true)

      # Set size so that the action plan link is always visible, otherwise
      # Capybara might decide it's a mobile and hide it inside a burger menu.
      resize_to 1920, 2400 do
        click_link 'Action Plan'
        find('.summary-arrow').click

        # Check for the new
        expect(page).to have_content recommendation.title
        expect(page).to have_content 'Low'
        expect(page).to have_content notes
        expect(page).to have_content Date.tomorrow.strftime('%d %b %y')
      end
    end

    it 'sends an event to Mixpanel with correct data' do
      # Clear log from previous events
      $tracker_log = []

      # Open the modal
      click_button 'Add to plan'

      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'Low', from: 'action_plan_item[severity]'
        fill_in 'action_plan_item[notes]', with: notes
      end

      expect do
        within '.modal' do
          click_button 'Add to plan'
          expect(page).not_to have_button 'Add to plan'
          expect(page).to have_button('Added to plan', disabled: true)
        end
      end.to change { $tracker_log.length }.by 4

      user = organisation.owner
      # Check the event and its properties are correct
      parsed_event_message = parse_mixpanel_message(:event)
      expect(parsed_event_message['data']['event']).to eq('Add action plan item')
      parsed_event_message_details = parsed_event_message['data']['properties']
      expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{user.id}")
      expect(parsed_event_message_details.dig('Item type')).to eq('Suggested')
      expect(parsed_event_message_details.dig('Deadline').to_date).to eq(Date.tomorrow)
      expect(parsed_event_message_details.dig('Priority level')).to eq('Low')
      expect(parsed_event_message_details.dig('Category')).to eq(ActionPlanItem.last.recommendation.category.humanize)
      expect(parsed_event_message_details.dig('Notes')).to be_truthy
      expect(parsed_event_message_details.dig('$email')).to eq(user.email)
      expect(parsed_event_message_details.dig('User role')).to eq(user.type.to_s.humanize)
      expect(parsed_event_message_details.dig('Organisation name')).to eq(user.organisation.name)

      # Look at profile properties
      # 1. Check first action plan added date - (set_once)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '$set_once')
      expect(parsed_profile_message['data']['$set_once'].dig('First custom item added').to_date).to eq(Date.current)

      # 2. Check number of action plan items added - (increment)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '$add')
      expect(parsed_profile_message['data']['$add'].dig('Number of custom items added')).to eq(1)

      # 3. Check the rest of people properties - (set)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set":')
      parsed_profile_message_details = parsed_profile_message['data']['$set']
      expect(parsed_profile_message_details.dig('$email')).to eq(user.email)
      expect(parsed_profile_message_details.dig('User role')).to eq(user.type.to_s.humanize)
      expect(parsed_profile_message_details.dig('Last custom item added').to_date).to eq(Date.current)
    end
  end

  it 'can be done only once for a particular recommendation' do
    # set the screen size so that the expand question button can always be found
    resize_to 1920, 2400 do
      click_button 'Add to plan'
      within '.modal' do
        click_button 'Add to plan'
        expect(page).not_to have_button 'Add to plan'
        expect(page).to have_button('Added to plan', disabled: true)
      end
      expect(page).not_to have_selector '.modal'
      expect(page).to have_button('Added to plan', disabled: true)

      visit "/assessments/#{assessment.id}/survey_results/staff"
      find("#expand-section-#{employee_answer.question.section.number}-question-scores")
        .scroll_to(:center)
        .click
      question_element = find("#expand-#{employee_answer.question.id}")
      page.scroll_to(question_element, :center)
      question_element.click
      # wait for it to stop loading
      expect(page).not_to have_text 'Loading...'
    end

    expect(page).not_to have_text 'Add to plan'
    expect(page).to have_text 'Added to plan'
  end

  context 'on the action plan page', js: true do
    let(:title) { 'Custom Title' }
    before do
      # Set size so that the action plan link is always visible, otherwise
      # Capybara might decide it's a mobile and hide it inside a burger menu.
      resize_to 1920, 2400 do
        click_link 'Action Plan'
      end
    end

    it 'can create a custom action plan item' do
      # Open the modal
      click_button 'Add custom item'

      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[title]', with: title
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'High', from: 'action_plan_item[severity]'
        select 'Communication', from: 'action_plan_item[category]'
        fill_in 'action_plan_item[notes]', with: notes
        click_button 'Add to plan'
        expect(page).not_to have_button 'Add to plan'
      end

      expect(page).to have_content title
      find('.summary-arrow').click
      expect(page).to have_content 'High'
      expect(page).to have_content 'Communication'
      expect(page).to have_content notes
      expect(page).to have_content Date.tomorrow.strftime('%d %b %y')
    end

    it 'cannot create a custom action plan item without a title and no event is sent to Mixpanel' do
      # Open the modal
      click_button 'Add custom item'

      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'High', from: 'action_plan_item[severity]'
        select 'Education', from: 'action_plan_item[category]'
        fill_in 'action_plan_item[notes]', with: notes
        expect do
          click_button 'Add to plan'
          message = page.find('input[name="action_plan_item[title]"]').native.attribute('validationMessage')
          expect(message).to be
        end.to change {
          $tracker_log.length
        }.by 0

        fill_in 'action_plan_item[title]', with: title
        click_button 'Add to plan'
        expect(page).not_to have_button 'Add to plan'
      end

      expect(page).to have_content title
    end

    it 'sends an event to Mixpanel with correct data' do
      # Clear log from previous events
      $tracker_log = []
      # Open the modal
      click_button 'Add custom item'
      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'High', from: 'action_plan_item[severity]'
        select 'Education', from: 'action_plan_item[category]'
        fill_in 'action_plan_item[title]', with: title
        fill_in 'action_plan_item[notes]', with: notes
      end

      expect do
        within '.modal' do
          click_button 'Add to plan'
          expect(page).not_to have_button 'Add to plan'
        end
        expect(page).to have_content title
      end.to change { $tracker_log.length }.by 4

      user = organisation.owner
      # Check the event and its properties are correct
      parsed_event_message = parse_mixpanel_message(:event)
      expect(parsed_event_message['data']['event']).to eq('Add action plan item')
      parsed_event_message_details = parsed_event_message['data']['properties']
      expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{user.id}")
      expect(parsed_event_message_details.dig('Item type')).to eq('Custom')
      expect(parsed_event_message_details.dig('Deadline').to_date).to eq(Date.tomorrow)
      expect(parsed_event_message_details.dig('Priority level')).to eq('High')
      expect(parsed_event_message_details.dig('Category')).to eq('Education')
      expect(parsed_event_message_details.dig('Notes')).to be_truthy
      expect(parsed_event_message_details.dig('$email')).to eq(user.email)
      expect(parsed_event_message_details.dig('User role')).to eq(user.type.to_s.humanize)
      expect(parsed_event_message_details.dig('Organisation name')).to eq(user.organisation.name)

      # Look at profile properties
      # 1. Check first action plan added date - (set_once)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '$set_once')
      expect(parsed_profile_message['data']['$set_once'].dig('First custom item added').to_date).to eq(Date.current)

      # 2. Check number of action plan items added - (increment)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '$add')
      expect(parsed_profile_message['data']['$add'].dig('Number of custom items added')).to eq(1)

      # 3. Check the rest of people properties - (set)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set":')
      parsed_profile_message_details = parsed_profile_message['data']['$set']
      expect(parsed_profile_message_details.dig('$email')).to eq(user.email)
      expect(parsed_profile_message_details.dig('User role')).to eq(user.type.to_s.humanize)
      expect(parsed_profile_message_details.dig('Last custom item added').to_date).to eq(Date.current)
    end
  end

  context 'with an already existing action plan item', js: true do
    let(:old_due_date) { 2.days.from_now.to_date }
    let!(:action_plan_item) do
      create :action_plan_item,
        category: :communication,
        due_date: old_due_date,
        severity: :low,
        organisation: organisation,
        created_by: organisation.owner
    end

    before do
      # Set size so that the action plan link is always visible, otherwise
      # Capybara might decide it's a mobile and hide it inside a burger menu.
      resize_to 1920, 2400 do
        click_link 'Action Plan'
      end
    end

    it 'can be edited from the action plan page' do
      expect(page).to have_content action_plan_item.title
      find('.summary-arrow').click

      expect(page).to have_button 'Edit'
      click_on 'Edit'

      within '.modal' do
        fill_in 'action_plan_item_title', with: 'New title'
        fill_in 'action_plan_item_notes', with: 'Notes!'
        select 'High', from: 'action_plan_item_severity'
        fill_in 'action_plan_item_due_date', with: Date.tomorrow

        click_button 'Save'
        expect(page).not_to have_button 'Save'
        expect(page).to have_button('Item updated', disabled: true)
      end
      expect(page).to have_content 'New title'
      first("[title='Expand action plan item']").click
      expect(page).to have_content('Notes!')
      expect(page).to_not have_content 'Low'
      expect(page).to have_content 'High'
      expect(page).to_not have_content old_due_date.strftime('%d %b %y')
      expect(page).to have_content Date.tomorrow.strftime('%d %b %y')
    end

    context 'if something goes wrong while updating' do
      context 'and the record is not found' do
        it 'RecordNotFound error is handled smoothly' do
          expect(page).to have_content action_plan_item.title
          find('.summary-arrow').click

          expect(page).to have_button 'Edit'
          click_on 'Edit'

          # Another user deletes the action plan item while this user is about
          # to edit it.
          action_plan_item.destroy!

          within '.modal' do
            fill_in 'action_plan_item_title', with: 'New title'
            fill_in 'action_plan_item_notes', with: 'Notes!'
            select 'High', from: 'action_plan_item_severity'
            fill_in 'action_plan_item_due_date', with: Date.tomorrow

            click_button 'Save'
            expect(page).not_to have_button 'Save'
            expect(page).to have_button('Updating item...', disabled: true)
            page.accept_alert
            expect(page).to have_button 'Save'
          end
        end
      end

      context 'and there is a generic ActiveRecord error' do
        before do
          allow_any_instance_of(ActionPlanItem).to receive(:update).and_return(false)
        end

        it 'is handled smoothly' do
          expect(page).to have_content action_plan_item.title
          find('.summary-arrow').click

          expect(page).to have_button 'Edit'
          click_on 'Edit'

          within '.modal' do
            fill_in 'action_plan_item_title', with: 'New title'
            fill_in 'action_plan_item_notes', with: 'Notes!'
            select 'High', from: 'action_plan_item_severity'
            fill_in 'action_plan_item_due_date', with: Date.tomorrow

            click_button 'Save'
            expect(page).not_to have_button 'Save'
            expect(page).to have_button('Updating item...', disabled: true)
            page.accept_alert
            expect(page).to have_button 'Save'
          end
        end
      end
    end

    context 'they are grouped into completed and upcoming items' do
      let!(:completed_action_plan_item) do
        create :action_plan_item,
          completed: true,
          organisation: organisation
      end

      before do
        # Set size so that the action plan link is always visible, otherwise
        # Capybara might decide it's a mobile and hide it inside a burger menu.
        resize_to 1920, 2400 do
          # reload page after completed_action_plan_item created
          click_link 'Action Plan'
          expect(page).to have_content action_plan_item.title
          expect(page).not_to have_content completed_action_plan_item.title
          expect(page).to have_text 'Completed'
          find('.text-center', text: 'Completed').click
        end
      end

      it 'completed action plan items can only be found in a completed tab' do
        expect(page).to have_content completed_action_plan_item.title
        expect(page).not_to have_content action_plan_item.title
      end

      it 'user stays on the completed tab after bringing the item back to the action plan' do
        expect(page).to have_content completed_action_plan_item.title
        find('.summary-arrow').click
        click_on 'Send back to action plan'
        expect(page).to have_text 'Item updated'
        expect(page).to_not have_content completed_action_plan_item.title
        find('.text-center', text: 'Upcoming').click
        expect(page).to have_content completed_action_plan_item.title
      end

      it 'user stays on the upcoming tab after completing the action plan' do
        find('.text-center', text: 'Upcoming').click
        expect(page).to have_content action_plan_item.title
        find('.summary-arrow').click
        click_on 'Mark as completed'
        expect(page).to have_text 'Item updated'
        expect(page).to_not have_content action_plan_item.title
        find('.text-center', text: 'Completed').click
        expect(page).to have_content action_plan_item.title
      end
    end

    it 'can be successfully deleted from the action plan page' do
      expect(page).to have_content action_plan_item.title
      find('.summary-arrow').click

      find("#test-delete-#{action_plan_item.id}").click
      page.accept_alert

      expect(page).not_to have_content action_plan_item.title
      expect(page).to have_text 'Currently there are no items in your action plan.'
    end
  end

  context 'with an existing action plan item created by a rep', js: true do
    let!(:location) { create :location, :with_representative, assessment: assessment }
    let(:rep) { location.representative }
    let(:old_due_date) { 2.days.from_now.to_date }
    let!(:action_plan_item) do
      create :action_plan_item,
        category: :communication,
        due_date: old_due_date,
        severity: :low,
        organisation: organisation,
        created_by: rep
    end

    before do
      # Set size so that the action plan link is always visible, otherwise
      # Capybara might decide it's a mobile and hide it inside a burger menu.
      resize_to 1920, 2400 do
        click_link 'Action Plan'
      end
    end

    it 'can be edited from the action plan page by the org owner' do
      expect(page).to have_content action_plan_item.title
      find('.summary-arrow').click
      expect(page).to have_button 'Edit'
      click_on 'Edit'

      within '.modal' do
        fill_in 'action_plan_item_title', with: 'New title'
        fill_in 'action_plan_item_notes', with: 'Notes!'
        select 'High', from: 'action_plan_item_severity'
        fill_in 'action_plan_item_due_date', with: Date.tomorrow

        click_button 'Save'
        expect(page).not_to have_button 'Save'
        expect(page).to have_button('Item updated', disabled: true)
      end
      expect(page).to have_content 'New title'
      first("[title='Expand action plan item']").click
      expect(page).to have_content 'Notes!'
      expect(page).to_not have_content 'Low'
      expect(page).to have_content 'High'
      expect(page).to_not have_content old_due_date.strftime('%d %b %y')
      expect(page).to have_content Date.tomorrow.strftime('%d %b %y')
    end

    it 'can be successfully deleted from the action plan page by the org owner' do
      expect(page).to have_content action_plan_item.title
      find('.summary-arrow').click

      find("#test-delete-#{action_plan_item.id}").click
      page.accept_alert

      expect(page).not_to have_content action_plan_item.title
      expect(page).to have_text 'Currently there are no items in your action plan.'
    end
  end
end
