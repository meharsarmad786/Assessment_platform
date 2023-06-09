require 'rails_helper'

RSpec.feature 'When managing action plan items as a rep', type: :feature, js: true do
  let(:edu_survey_employee) { FactoryBot.create :survey, :employee }
  let!(:edu_section) { FactoryBot.create :section, survey: edu_survey_employee }
  let!(:notes) { 'Notes for the Action Plan Item' }
  let!(:organisation) { create(:organisation, :complete_with_info) }
  let(:rep_answer) { create(:answer, :progress) }
  let!(:assessment) { rep_answer.submission.assessment }
  let!(:location) { create :location, :with_representative, assessment: assessment }
  let(:rep) { location.representative }
  let(:employee_answer) { create(:answer, :likert) }
  let!(:recommendation) { create :recommendation, question: employee_answer.question }

  before do
    assessment.update!(organisation: organisation)
    employee_answer.submission.result.employee.update!(organisation: organisation)
    employee_answer.submission.update!(assessment: assessment)
    employee_answer.question.update!(section: edu_section)

    sign_in_and_otp organisation.owner
    complete_assessment(organisation, assessment, rep_answer, employee_answer)

    sign_out organisation.owner
    visit root_path

    rep.update(confirmed_at: Time.now)
    sign_in_and_otp rep

    # size the screen so that question_element is always rendered in view.
    resize_to 1920, 2400 do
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
        # Visit the Action plan page
        click_link 'Action Plan'
        find('.summary-arrow').click

        # Check for the new
        expect(page).to have_content recommendation.title
        expect(page).to have_content 'Low'
        expect(page).to have_content notes
        expect(page).to have_content Date.tomorrow.strftime('%d %b %y')
      end
    end

    it 'Mixpanel receives an event tracking with correct data' do
      # Clear log from previous events
      $tracker_log = []
      # Open the modal
      click_button 'Add to plan'
      expect do
        # Fill in additional details
        within '.modal' do
          fill_in 'action_plan_item[due_date]', with: Date.tomorrow
          select 'Low', from: 'action_plan_item[severity]'
          fill_in 'action_plan_item[notes]', with: notes
          click_button 'Add to plan'
          expect(page).not_to have_button 'Add to plan'
          expect(page).to have_button('Added to plan', disabled: true)
        end
      end.to change { $tracker_log.length }.by 4

      # expect modal to be gone
      expect(page).not_to have_selector '.modal'
      expect(page).to have_button('Added to plan', disabled: true)

      # The full test of data is in spec/features/managing_action_plan_items_spec.rb
      # Check the event and its properties are correct
      parsed_event_message = parse_mixpanel_message(:event)
      expect(parsed_event_message['data']['event']).to eq('Add action plan item')
      parsed_event_message_details = parsed_event_message['data']['properties']
      expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{rep.id}")
      expect(parsed_event_message_details.dig('Item type')).to eq('Suggested')
      expect(parsed_event_message_details.dig('$email')).to eq(rep.email)
      expect(parsed_event_message_details.dig('User role')).to eq(rep.type.to_s.humanize)
      expect(parsed_event_message_details.dig('Organisation name')).to eq(rep.organisation.name)

      # Check the rest of people properties - (set)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set":')
      parsed_profile_message_details = parsed_profile_message['data']['$set']
      expect(parsed_profile_message_details.dig('$email')).to eq(rep.email)
      expect(parsed_profile_message_details.dig('User role')).to eq(rep.type.to_s.humanize)
    end
  end

  it 'can be added to a plan only once for a particular recommendation' do
    # size the screen so that question_element is always rendered in view.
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
      expect(page).to have_content 'Your staff are finished.'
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

    it 'cannot create a custom action plan item without a title' do
      # Open the modal
      click_button 'Add custom item'

      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'High', from: 'action_plan_item[severity]'
        select 'Education', from: 'action_plan_item[category]'
        fill_in 'action_plan_item[notes]', with: notes
        click_button 'Add to plan'

        message = page.find('input[name="action_plan_item[title]"]').native.attribute('validationMessage')
        expect(message).to be

        fill_in 'action_plan_item[title]', with: title
        click_button 'Add to plan'
        expect(page).not_to have_button 'Add to plan'
      end

      expect(page).to have_content title
    end
  end

  context 'creating custom action plan item' do
    let(:title) { 'Custom Title' }

    it 'is tracked by Mixpanel with the correct data' do
      # Clear log from previous events
      $tracker_log = []

      # Set size so that the action plan link is always visible, otherwise
      # Capybara might decide it's a mobile and hide it inside a burger menu.
      resize_to 1920, 2400 do
        click_link 'Action Plan'
      end
      # Open the modal
      click_button 'Add custom item'
      # Fill in additional details
      within '.modal' do
        fill_in 'action_plan_item[title]', with: title
        fill_in 'action_plan_item[due_date]', with: Date.tomorrow
        select 'High', from: 'action_plan_item[severity]'
        select 'Communication', from: 'action_plan_item[category]'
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

      # The full test of data is in spec/features/managing_action_plan_items_spec.rb
      # Check the event and its properties are correct
      parsed_event_message = parse_mixpanel_message(:event)
      expect(parsed_event_message['data']['event']).to eq('Add action plan item')
      parsed_event_message_details = parsed_event_message['data']['properties']
      expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{rep.id}")
      expect(parsed_event_message_details.dig('Item type')).to eq('Custom')
      expect(parsed_event_message_details.dig('$email')).to eq(rep.email)
      expect(parsed_event_message_details.dig('User role')).to eq(rep.type.to_s.humanize)
      expect(parsed_event_message_details.dig('Organisation name')).to eq(rep.organisation.name)

      # Check the rest of people properties - (set)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set":')
      parsed_profile_message_details = parsed_profile_message['data']['$set']
      expect(parsed_profile_message_details.dig('$email')).to eq(rep.email)
      expect(parsed_profile_message_details.dig('User role')).to eq(rep.type.to_s.humanize)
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
        created_by: rep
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
      expect(page).to have_content 'Notes!'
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

    it 'can be successfully deleted from the action plan page' do
      expect(page).to have_content action_plan_item.title
      find('.summary-arrow').click

      find("#test-delete-#{action_plan_item.id}").click
      page.accept_alert

      expect(page).not_to have_content action_plan_item.title
      expect(page).to have_text 'Currently there are no items in your action plan.'
    end
  end
end
