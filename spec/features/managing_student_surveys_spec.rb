require 'rails_helper'

RSpec.describe 'Managing student surveys', type: :feature, js: true do
  let(:assessment) { create :assessment, :employee_assessment_launched }
  let(:user) { create :user, :confirmed, :representative }

  context 'when not an owner of an organisation' do
    before do
      sign_in_and_otp user
    end

    it 'Student Results link is not displayed' do
      # We have two navbars: one for desktop and another for mobile (a burger menu).
      # Here we're just making sure that we see a desktop layout.
      resize_to 1920, 1200 do
        visit '/'

        expect(page).to_not have_link('Student Surveys')
      end
    end
  end

  context 'when an owner of an organisation' do
    before do
      sign_in_and_otp assessment.organisation.owner
    end

    context 'and when Student Surveys are not enabled' do
      it 'can request by clicking a link' do
        # We have two navbars: one for desktop and another for mobile (a burger menu).
        # Here we're just making sure that we see a desktop layout.
        resize_to 1920, 1200 do
          visit '/'

          page.find('a', class: 'test-student-surveys').click
          page.accept_alert
          message = 'Thanks for registering your interest in student surveys. One of our team will be in touch soon!'
          expect(page).to have_content(message)
        end
      end
    end

    context 'when Student Surveys are enabled but Staff Assessment is not processed' do
      before do
        assessment.organisation.enable_student_surveys!
      end

      it 'clicking a Student Results link is disabled' do
        # We have two navbars: one for desktop and another for mobile (a burger menu).
        # Here we're just making sure that we see a desktop layout.
        resize_to 1920, 1200 do
          visit '/'

          # link_to_if helper compiles it into a simple div instead of a link if not meeting the condition
          expect(page).to_not have_link('Student Results')
        end
      end
    end

    context 'when Student Surveys are enabled and Staff Assessment is processed' do
      before do
        assessment.organisation.enable_student_surveys!
        assessment.transition_to! :employee_assessment_closed
        assessment.transition_to! :employee_assessment_processed
      end

      it 'Student Results link is visible but disabled' do
        # We have two navbars: one for desktop and another for mobile (a burger menu).
        # Here we're just making sure that we see a desktop layout.
        resize_to 1920, 1200 do
          visit '/'
          disabled_link = find('div', text: 'Student Results', class: 'text-grey-2', visible: true)

          expect(disabled_link).to be_present
        end
      end
    end

    context 'when Student Surveys are enabled and Student Survey is processed' do
      let!(:assessment) { create :assessment, :employee_assessment_processed }
      let!(:student_survey) { create :survey, :student }
      let!(:student_assessment_survey) { create :assessment_survey, :student, assessment: assessment, survey: student_survey }
      let!(:submission) { create :submission, :student, :submitted, assessment: assessment }

      before do
        assessment.organisation.enable_student_surveys!
        assessment.launch_student_survey!
        visit '/'

        Sidekiq::Testing.inline! do
          page.click_link('Close Survey')
          # Wait for page to transition whilst still running Sidekiq inline.
          expect(page).not_to have_content "Once your students have completed and submitted their assessments, hit 'Close Survey' to view the full results."
        end
      end

      it 'Student Results link is visible and enabled' do
        # We have two navbars: one for desktop and another for mobile (a burger menu).
        # Here we're just making sure that we see a desktop layout.
        resize_to 1920, 1200 do
          visit '/'

          expect(page).to have_link('Student Results')
        end
      end
    end
  end
end
