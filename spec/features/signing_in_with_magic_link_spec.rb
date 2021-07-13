require 'rails_helper'

RSpec.describe 'Signing in with a magic link' do
  include ActiveSupport::Testing::TimeHelpers

  # So we can load the first section of the questionnaire.
  let!(:section) { FactoryBot.create :section, :business_employee, number: 1}

  let!(:assessment) { create(:assessment, :employee_assessment_launched) }
  let!(:assessment_survey) { AssessmentSurvey.create(assessment: assessment, survey: section.survey, respondent_type: section.survey.respondent_type) }
  let(:organisation) { assessment.organisation }
  let(:domain) { organisation.permitted_domains }

  context 'with a work email' do
    let(:email) { FFaker::Internet.email.gsub(/@.+$/, "@#{domain}") }

    it 'works' do
      visit new_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      open_email(email)
      visit_in_email('Sign in to the GEC')
      expect(page).to have_text("You have been invited by your organisation")
      click_link "Let's do this!"
      # Make sure we're on an assessment
      expect(page).to have_content 'Employee assessment'
      expect(page).to have_button('Continue')
    end

    context 'with an education organisation' do
      let!(:school_section) { FactoryBot.create :section, :school_employee, number: 1}
      let!(:assessment_survey) { AssessmentSurvey.create(assessment: assessment, survey: school_section.survey, respondent_type: school_section.survey.respondent_type) }

      before do
        organisation.update(organisation_type: 'school')
      end

      it 'works' do
        visit new_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        visit_in_email('Sign in to the GEC')
        expect(page).to have_text("You have been invited by your organisation")
        click_link "Let's do this!"
        # Make sure we're on a school assessment
        expect(page).to have_content 'Staff assessment'
        expect(page).to have_button('Continue')
      end
    end

    context 'when there is more than one permitted domain' do
      let(:other_domain) { FFaker::Internet.domain_name }
      let(:email) { FFaker::Internet.email.gsub(/@.+$/, "@#{other_domain}") }

      before do
        organisation.update!(permitted_domains: "#{domain},#{other_domain}")
      end

      it 'works' do
        visit new_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        visit_in_email('Sign in to the GEC')
        expect(page).to have_text("You have been invited by your organisation")
        click_link "Let's do this!"
        # Make sure we're on an assessment
        expect(page).to have_content 'Employee assessment'
        expect(page).to have_button('Continue')
      end

      context 'when there is whitespace in the permitted domains' do
        before do
          organisation.update!(permitted_domains: "#{domain}, #{other_domain}")
        end

        it 'works' do
          visit new_magic_link_path(organisation)
          fill_in 'email', with: email
          click_button 'Send me a link'
          open_email(email)
          visit_in_email('Sign in to the GEC')
          expect(page).to have_text("You have been invited by your organisation")
          click_link "Let's do this!"
          # Make sure we're on an assessment
          expect(page).to have_content 'Employee assessment'
          expect(page).to have_button('Continue')
        end
      end

      context 'trying to sign up twice with the same email' do
        before do
          visit new_magic_link_path(organisation)
          fill_in 'email', with: email
          click_button 'Send me a link'
          open_email(email)
          visit_in_email('Sign in to the GEC')
          click_link "Let's do this!"
          # This is a bit of a hack and doesn't represent actually completing
          # an assessment, so this test is a lil' limited for catching edge
          # cases, but we were under a bit of time pressure
          Employee.find_by(email: email)
            .employee_assessments.first
            .submission.update(submitted_at: Time.now)
        end

        it 'shows an error the second time and does not change the number of employee records' do
          expect {
            visit new_magic_link_path(organisation)
            fill_in 'email', with: email
            click_button 'Send me a link'
            open_email(email)
            visit_in_email('Sign in to the GEC')
            expect(page).to have_text("An assessment has already been submitted for that email address.")
          }.to_not change {
            organisation.employees.where(email: email).reload.count
          }.from(1)
        end

        context "by directly re-visiting /employee_assessments/start" do
          it 'should show the user a error message' do
            expect {
              visit landing_page_employee_assessments_path
              click_link "Let's do this!"
              expect(page).to have_text("An assessment has already been submitted for that email address.")
            }.to_not change {
              organisation.employees.where(email: email).reload.count
            }.from(1)
          end
        end
      end

      context 'after the assessment has been closed' do
        before do
          assessment.transition_to! :employee_assessment_closed
        end

        it 'shows a message to say the assessment is unavailable' do
          visit new_magic_link_path(organisation)
          expect(page).to have_content 'Sorry, that assessment is unavailable'
        end
      end
    end

    context 'if you take a while to click the link' do
      it 'shows an error' do
        visit new_magic_link_path(organisation)
        fill_in 'email', with: email
        click_button 'Send me a link'
        open_email(email)
        travel(1.day) do
          visit_in_email('Sign in to the GEC')
          expect(page).to have_text("valid or has expired")
        end

        # Make sure you also can't get in.
        visit new_employee_assessment_path
        expect(page).to have_text("You must be signed in as an employee")
      end
    end

  end

  context 'with some other email' do
    let(:email) { FFaker::Internet.email.gsub(/@.+$/, '@some.other.email') }

    it 'shows an error' do
      visit new_magic_link_path(organisation)
      fill_in 'email', with: email
      click_button 'Send me a link'
      expect(page).to have_text("You need an organisational email address in order to complete this assessment")
      # This isn't the _greatest_ way of testing an email isn't sent, but
      # I think it'll do for now, as this is just a safety check.
      expect {
        open_email email
      }.to raise_error(EmailSpec::CouldNotFindEmailError)
    end
  end
end
