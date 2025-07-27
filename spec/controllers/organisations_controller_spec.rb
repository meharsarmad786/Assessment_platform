require 'rails_helper'

RSpec.describe OrganisationsController do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation }
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, organisation: organisation }
  let!(:self_assessment) { FactoryBot.create :self_assessment, user: user }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }

  let(:params) do
    {
      id: organisation.id,
      self_assessment_id: self_assessment.id,
      organisation: {
        reason_for_signup: reason_for_signup
      },
      assessment: {
        gender_pay_gap: 10
      }
    }
  end

  context 'editing an organisation' do
    context 'as a non-organisation owner' do
      before do
        sign_in user
      end

      it 'does not allow editing' do
        patch :update, params: params
        expect(flash.alert).to include('You do not have permission to do that')
      end
    end

    context 'as the organisation owner' do
      before do
        organisation.update(owner: user)
        sign_in user
      end

      it 'shows an error if not all the fields are present' do
        patch :update, params: params
        expect(flash.alert).to include('Please complete all the fields')
        expect(organisation.reload.reason_for_signup).to eq reason_for_signup
      end
    end
  end

  context 'requesting demographic data for an organisation' do
    context 'as a non-organisation owner' do
      before do
        sign_in user
      end

      it 'does not allow editing' do
        post :data_request, params: { id: organisation.id }
        expect(flash.alert).to include('You do not have permission to do that')
      end
    end

    context 'as the organisation owner' do
      before do
        organisation.update(owner: user)
        sign_in user
      end

      context 'with an assessment that has not been processed' do
        it 'shows an error ' do
          message = <<~WARN.squish
            You can only request your demographic data if your assessment
            has been completed.
          WARN
          post :data_request, params: { id: organisation.id }
          expect(flash.alert).to eq(message)
        end
      end

      context 'with an assessment that has been processed' do
        before do
          assessment.transition_to! :self_assessment_closed
          assessment.transition_to! :employee_assessment_launched
          assessment.transition_to! :employee_assessment_closed
          assessment.transition_to! :employee_assessment_processed
        end

        it 'sends an email' do
          expect do
            perform_enqueued_jobs do
              post :data_request, params: { id: organisation.id }
              expect(flash.notice).to include("We'll be in touch")
            end
          end.to change { ActionMailer::Base.deliveries.size }.by(1)
        end
      end
    end
  end

  # POST '/organisations/:id/student_survey_request'
  context 'requesting student surveys for an organisation' do
    context 'as a non-organisation owner' do
      before do
        sign_in user
      end

      it 'does not allow requesting student surveys' do
        post :student_survey_request, params: { id: organisation.id }
        expect(flash.alert).to include('You do not have permission to do that')
      end
    end

    context 'as an organisation owner' do
      before do
        organisation.update(owner: user)
        sign_in user
      end

      context 'with Student Surveys disabled' do
        context 'allows requesting for Student Surveys' do
          it 'shows a confirmation message' do
            message = 'Thanks for registering your interest in student surveys. One of our team will be in touch soon!'
            post :student_survey_request, params: { id: organisation.id }
            expect(flash.notice).to eq(message)
          end

          it 'sends a correct email' do
            expect(organisation.student_surveys_enabled_at).to eq(nil)

            expect do
              perform_enqueued_jobs do
                post :student_survey_request, params: { id: organisation.id }
              end
            end.to change { ActionMailer::Base.deliveries.size }.by(1)

            email = ActionMailer::Base.deliveries.last
            # check the recipient
            # Unless the app is running in Production, this email is sent to techsupport@thegec.education
            expect(email.to).to include('techsupport@thegec.education')
            # check the subject
            expect(email.subject).to eq("#{organisation.name} is interested in purchasing student surveys")
            # check the body
            expect(email.body.to_s).to include("#{organisation.name} is interested in purchasing student surveys to add to their existing staff survey subscription.")
            expect(email.body.to_s).to include('Please reach out to the organisation owner to let them know that you have received this request and advise them on next steps.')
          end

          context 'with a different recipient' do
            before do
              stub_const('ENV', ENV.to_hash.merge('SUPPORT_EMAIL_ADDRESS' => 'support@example.org'))
            end

            it 'sends to a recipient specified by an environment variable' do
              expect(organisation.student_surveys_enabled_at).to eq(nil)
              perform_enqueued_jobs do
                post :student_survey_request, params: { id: organisation.id }
              end
              email = ActionMailer::Base.deliveries.last
              expect(email.to).to include('support@example.org')
            end
          end
        end

        context 'with Student Surveys enabled' do
          before do
            organisation.enable_student_surveys!
          end

          it 'returns early and does not send email to the GEC' do
            expect do
              perform_enqueued_jobs do
                post :student_survey_request, params: { id: organisation.id }
                expect(flash.notice).to eq(nil)
              end
            end.to_not change { ActionMailer::Base.deliveries.size }
          end
        end
      end
    end
  end
end
