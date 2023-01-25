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

        expect(page).to_not have_css('a', class: 'test-student-surveys')
      end
    end
  end

  context 'when an owner of an organisation' do
    before do
      sign_in_and_otp assessment.organisation.owner
    end

    context 'and when Student Surveys are not enabled' do
      it 'can request by clicking a link and send an email to the GEC' do
        # We have two navbars: one for desktop and another for mobile (a burger menu).
        # Here we're just making sure that we see a desktop layout.
        resize_to 1920, 1200 do
          visit '/'

          perform_enqueued_jobs do
            page.find('a', class: 'test-student-surveys').click
            page.accept_alert
            message = 'Thanks for registering your interest in student surveys. One of our team will be in touch soon!'
            expect(page).to have_content(message)
          end
        end

        # Unless the app is running in Production, this email is sent
        # to dev@pixielabs.io
        email = 'dev@pixielabs.io'
        organisation = assessment.organisation
        subject = "#{organisation.name} is interested in purchasing student surveys"

        open_email(email, with_subject: subject)

        email_content = "#{organisation.name} is interested in purchasing student surveys to add to their existing staff survey description. Please reach out to #{organisation.owner.email} for more information."

        expect(current_email).to have_content email_content
      end
    end

    context 'when Student Surveys are enabled but Staff Assessment is not processed' do
      before do
        assessment.organisation.update(student_surveys_enabled_at: Time.now)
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
        assessment.organisation.update(student_surveys_enabled_at: Time.now)
        assessment.transition_to! :employee_assessment_closed
        assessment.transition_to! :employee_assessment_processed
      end

      it 'Student Results link is enabled' do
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
