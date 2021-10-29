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

      it 'can view a single resource' do
        resource_link = all("##{dashboard_education_resource_title.parameterize}").first
        resource_link.click
        expect(page).to have_content dashboard_education_resource_title
        expect(page).to have_content 'This is the intro copy for the education resource'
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
            expect(page).to have_content 'Here are some recommended resources'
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
