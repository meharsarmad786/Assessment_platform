require 'rails_helper'

RSpec.describe 'Launching the student survey', js: true, type: :feature do
  context 'with student surveys enabled' do
    let!(:organisation) { create :organisation, :multi_academy_trust, :with_student_surveys_enabled }

    context 'with staff surveys processed' do
      let!(:assessment) { create :assessment, :employee_assessment_processed, organisation: organisation }

      context 'on the dashboard, as an organisation owner' do
        let(:owner) { assessment.organisation.owner }

        before do
          sign_in_and_otp owner
          visit root_path
        end

        it 'can see the student survey widget' do
          expect(page).to have_content('Launch Student Survey')
        end

        it 'can launch the student survey' do
          click_link 'Launch Survey'
          expect(page).to have_content('You have launched your Student Surveys')
          expect(page).to have_content("Please contact your school champions to find and share the setting-specific survey URL's from their dashboard.")
        end
      end

      context 'on the dashboard, as a champion' do
        let!(:location) { create :location, :with_representative, assessment: assessment }
        let(:champion) { location.representative }

        before do
          # make sure champion is confirmed
          champion.confirm
          sign_in_and_otp champion
          visit root_path
        end

        it 'cannot see the launch student survey widget' do
          expect(page).not_to have_content('Launch Student Survey')
        end

        context 'with student surveys launched' do
          before do
            assessment.launch_student_survey!
          end

          it 'can see the link to send out' do
            # reload the page
            visit root_path
            expect(page).to have_content("Share this link with your students at #{location.name}")
          end
        end
      end
    end

    context 'before staff surveys are processed' do
      let!(:assessment) { create :assessment, organisation: organisation }

      context 'on the dashboard, as an organisation owner' do
        let(:owner) { assessment.organisation.owner }

        before do
          sign_in_and_otp owner
        end

        it 'cannot see the student survey widget' do
          visit root_path
          expect(page).not_to have_content('Launch Student Survey')
        end
      end
    end
  end
end
