require 'rails_helper'

RSpec.describe 'Filling out student survey', js: true, type: :feature do
  context 'state school with student surveys enabled' do
    let(:organisation) { create :organisation, :with_student_surveys_enabled }

    context 'with staff surveys processed' do
      let(:assessment) { create :assessment, :employee_assessment_processed, organisation: organisation }

      context 'and student surveys launched' do
        let(:owner) { assessment.organisation.owner }

        before do
          sign_in_and_otp owner
          visit root_path
          expect(page).to have_content('Launch Student Survey')
          click_link 'Launch Survey'
          expect(page).to have_content('You have launched your Student Surveys')
          expect(page).to have_content('Share this link with your students')
          sign_out owner
        end

        it 'student can see a welcome page' do
          visit "/organisations/#{organisation.id}/student_surveys/start"

          expect(page).to have_content('Welcome!')
          expect(page).to have_content('Congratulations! You have been invited to answer the GEC Student Survey')
        end
      end
    end
  end
end
