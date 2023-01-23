require 'rails_helper'

RSpec.describe 'Organisations', type: :request do
  let(:user) { FactoryBot.create :user, :representative }
  let(:organisation) { FactoryBot.create :organisation }
  # let(:owner) { FactoryBot.create :user, :confirmed, organisation_id: organisation }
  # let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, organisation: organisation }
  # let!(:self_assessment) { FactoryBot.create :self_assessment, user: user }
  # let(:reason_for_signup) { FFaker::Company.catch_phrase }

  context 'requesting student surveys for an organisation' do
    context 'as a non-organisation owner' do
      before do
        sign_in user
      end

      it 'is not allowed' do
        pp user.type == :owner
        post student_survey_request_organisation_path(organisation)
        expect(flash[:alert]).to include('You do not have permission to do that')
      end
    end

    context 'as the organisation owner' do
      before do
        sign_in organisation.owner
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
end
