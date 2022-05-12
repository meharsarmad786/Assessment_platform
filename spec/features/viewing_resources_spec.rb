require 'rails_helper'

RSpec.describe 'Viewing the resources' do
  let(:dashboard_business_resource_title) { 'TEST Dashboard - Business resource' }
  let(:category_dashboard_business_resource_title) { 'TEST Category-1 Dashboard - Business resource' }
  let(:not_dashboard_business_resource_title) { 'TEST Not dashboard - Business resource' }
  let(:dashboard_education_resource_title) { 'TEST Dashboard - Education resource' }
  let(:category_dashboard_education_resource_title) { 'TEST Category-1 Dashboard - Education resource' }
  let(:not_dashboard_education_resource_title) { 'TEST Not dashboard - Education resource' }

  it 'doesnt work if you are not signed in' do
    visit '/resources'
    message = "If you're a member of staff at an organisation/school that " \
              'uses the GEC, you need a link to access the library; ' \
              "ask your GEC representative or champion. If you're a GEC user, " \
              'please sign in.'
    expect(page).to have_text(message)
  end

  context 'signed in as an organisation owner who has not yet launched their assessment' do
    let(:organisation) { create :organisation, :complete_with_info }
    let!(:assessment) { create :assessment, organisation: organisation }

    before do
      sign_in_and_otp assessment.organisation.owner
      visit '/resources'
    end

    it 'does not let you view resources' do
      expect(page).to have_content 'You need to finish setting up your assessment'
    end

    context 'after launching' do
      before do
        assessment.transition_to! :setting_up
        assessment.transition_to! :self_assessment_launched
        visit '/resources'
      end

      it 'lets you view resources' do
        expect(page).to have_content 'GEC Library'
        expect(page).to have_link dashboard_business_resource_title
      end
    end
  end

  context 'signed in as an organisation owner' do
    let(:organisation) { create :organisation, :complete_with_info }
    let!(:assessment) { create :assessment, :self_assessment_launched, organisation: organisation }

    before do
      sign_in_and_otp assessment.organisation.owner
      visit '/'
    end

    context 'for a school' do
      before do
        assessment.organisation.update!(organisation_type: :school)
        visit '/resources'
      end

      it 'can view the resource hub' do
        expect(page).to have_content 'GEC Library'
        expect(page).to have_link dashboard_education_resource_title
        expect(page).to have_link not_dashboard_education_resource_title
      end

      context 'when viewing a single record' do
        it 'can view a single resource' do
          resource_link = all("##{dashboard_education_resource_title.parameterize}").first
          resource_link.click
          expect(page).to have_content dashboard_education_resource_title
          expect(page).to have_content 'This is the intro copy for the education resource'
        end

        it 'track View Resource in Mixpanel' do
          resource_link = all("##{dashboard_education_resource_title.parameterize}").first
          expect { resource_link.click }.to change { $tracker_log.length }.by 4
        end

        it 'sends correct data to Mixpanel' do
          resource_link = all("##{dashboard_education_resource_title.parameterize}").first
          resource_link.click

          # Check whether event properties are right
          tracked_event = $tracker_log.find do |event|
            event[:type] == :event
          end
          parsed_event_message = JSON.parse(tracked_event[:message])

          # Look at message data, specifically the event name
          expect(parsed_event_message['data']['event']).to eq('View Resource')

          # Look at event properties
          parsed_event_message_details = parsed_event_message['data']['properties']
          user = assessment.organisation.owner

          expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{user.id}")
          expect(parsed_event_message_details.dig('Resource category')).to eq('Category 2')
          expect(parsed_event_message_details.dig('Resource media type')).to eq('Playbook')
          expect(parsed_event_message_details.dig('Resource type')).to eq('Education')
          expect(parsed_event_message_details.dig('$email')).to eq(user.email)
          expect(parsed_event_message_details.dig('User Role')).to eq(user.type.to_s.capitalize)
          expect(parsed_event_message_details.dig('Organisation Type')).to eq(organisation.organisation_type.capitalize)

          # Look at profile properties
          # 1. Check first reseource viewed date - (set_once)
          tracked_profile = $tracker_log.find do |event|
            event[:type] == :profile_update &&
            event[:message].include?('$set_once')
          end
          parsed_profile_message = JSON.parse(tracked_profile[:message])

          expect(parsed_profile_message['data']['$set_once'].dig('First Resource Viewed').to_date).to eq(Date.current)

          # 2. Check number of resources viewed - (increment)
          tracked_profile = $tracker_log.find do |event|
            event[:type] == :profile_update &&
            event[:message].include?('$add')
          end
          parsed_profile_message = JSON.parse(tracked_profile[:message])

          expect(parsed_profile_message['data']['$add'].dig('# of Resources Viewed')).to eq(1)

          # 3. Check the rest of people properties - (set)
          tracked_profile = $tracker_log.find do |event|
            event[:type] == :profile_update &&
            event[:message].include?('"$set":')
          end
          parsed_profile_message = JSON.parse(tracked_profile[:message])
          parsed_profile_message_details = parsed_profile_message['data']['$set']

          expect(parsed_profile_message_details.dig('$email')).to eq(user.email)
          expect(parsed_profile_message_details.dig('Organisation Type')).to eq(user.organisation.organisation_type.capitalize)
          expect(parsed_profile_message_details.dig('User Role')).to eq(user.type.to_s.capitalize)
          expect(parsed_profile_message_details.dig('Last Resource Viewed').to_date).to eq(Date.current)
        end
      end

      it 'can view a category' do
        # on dashboard
        expect(page).to have_content 'Category 1'
        expect(page).to have_content 'Category 2'
        # click category page link
        click_link 'Category 1'
        # on category page
        # expect page title
        expect(page).to have_content 'Category 1'
        expect(page).not_to have_content 'Category 2'
        # expect resources
        expect(page).to have_link category_dashboard_education_resource_title
        expect(page).not_to have_link dashboard_education_resource_title
        # media types
        expect(page).to have_content 'Playbook'
      end
    end

    context 'for a business' do
      context 'on the dashboard' do
        it 'shows a sample of resources' do
          expect(page).to have_content 'Your eLearning modules will appear here'
          expect(page).to have_content dashboard_business_resource_title
        end

        context 'once the self assessment is complete' do
          let!(:submission) { FactoryBot.create :submission, :representative, assessment: assessment }

          before do
            assessment.organisation.update!(
              industry: Industry.names.sample,
              reason_for_signup: 'I love the GEC'
            )
            submission.result.update(user: assessment.organisation.owner)
            submission.update(submitted_at: Time.now)
            assessment.transition_to! :self_assessment_closed
          end

          it 'links to the recommended resources' do
            visit '/'
            expect(page).to have_content 'GEC Library'
            expect(page).to have_link dashboard_business_resource_title
            expect(page).to have_link 'View all resources'
          end

          it 'does not show resources that are not marked to be shown' do
            expect(page).to_not have_content not_dashboard_business_resource_title
          end

          it 'does not show education resources' do
            expect(page).to_not have_content dashboard_education_resource_title
          end
        end
      end

      it 'can see the resources hub' do
        visit '/resources'
        expect(page).to have_content 'GEC Library'
        expect(page).to have_link dashboard_business_resource_title
      end

      it 'can view a single resource' do
        visit '/resources'
        click_link dashboard_business_resource_title
        expect(page).to have_content dashboard_business_resource_title
        expect(page).to have_content '1'
        expect(page).to have_content 'Assess and Address Your Biases'
      end

      it 'can view a category' do
        visit '/resources'
        # on dashboard
        expect(page).to have_content 'Category 1'
        expect(page).to have_content 'Category 2'
        # click category page link
        click_link 'Category 1'
        # on category page
        # expect page title
        expect(page).to have_content 'Category 1'
        expect(page).not_to have_content 'Category 2'
        # expect resources
        expect(page).to have_link category_dashboard_business_resource_title
        expect(page).not_to have_link dashboard_business_resource_title
        # expect media types
        expect(page).to have_content 'Playbook'
      end
    end
  end

  context 'signed in as a rep' do
    let!(:location) { create :location, :with_representative }

    before do
      location.representative.update!(confirmed_at: Time.now)
      sign_in_and_otp location.representative
    end

    it 'works' do
      visit '/resources'
      expect(page).to have_content 'TEST Dashboard - Business resource'
    end
  end
end
