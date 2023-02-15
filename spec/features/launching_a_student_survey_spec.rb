require 'rails_helper'

RSpec.describe 'Launching the student survey', js: true, type: :feature do
  let(:survey) { create :survey, :student }
  let!(:active_student_survey) { ActiveSurvey.create(survey: survey, respondent_type: :student) }

  context 'MAT with student surveys enabled' do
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
          expect(page).to have_content("Please contact your champions to find and share the setting-specific survey URL's from their dashboard.")
        end

        context 'with student surveys launched and student survey submissions' do
          before do
            submission = FactoryBot.create(:submission, :student, :submitted, assessment: assessment)
            FactoryBot.create_list(:answer, 3, :student_tick, submission: submission)

            assessment.launch_student_survey!
          end

          it 'can see the engagement statistics once submissions have come in' do
            # reload the page
            visit root_path
            expect(page).to have_content('Your completion rate is')
            expect(page).to have_content('10%')
          end

          it 'displays the result sample' do
            # reload the page
            visit root_path
            expect(page).to have_content('Your student results will appear here once you have closed the surveys')
          end

          it 'can close the student survey and see the processing widget output' do
            # reload the page
            visit root_path

            expect(page).to have_content('Finished?')
            expect(page).to have_content("Once your students have completed and submitted their assessments, hit 'Close Survey' to view the full results")

            expect(ProcessStudentSurveyWorker).to receive(:perform_async).with(assessment.id)
            click_link 'Close Survey'

            expect(page).to have_content('Your Student Survey is being processed')
            expect(page).not_to have_content('Close Survey')

            expect(page).not_to have_content('Your student results will appear here once you have closed the surveys')
          end

          it 'can close the student survey' do
            # reload the page
            visit root_path

            expect(page).to have_content('Finished?')
            expect(page).to have_content("Once your students have completed and submitted their assessments, hit 'Close Survey' to view the full results")

            Sidekiq::Testing.inline! do
              click_link 'Close Survey'

              expect(page).to have_content('Here are your Student results')
            end
          end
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

  context 'state school with student surveys enabled' do
    let!(:organisation) { create :organisation, :with_student_surveys_enabled }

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
          expect(page).to have_content('Share this link with your students')
        end

        context 'with student surveys launched and student survey submissions' do
          before do
            submission = FactoryBot.create(:submission, :student, :submitted, assessment: assessment)
            FactoryBot.create(:answer, :progress, submission: submission)

            assessment.launch_student_survey!
          end

          it 'can see the engagement statistics once submissions have come in' do
            # reload the page
            visit root_path
            expect(page).to have_content('Your completion rate is')
            expect(page).to have_content('10%')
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
