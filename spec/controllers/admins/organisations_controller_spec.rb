require 'rails_helper'

RSpec.describe Admins::OrganisationsController do
  let!(:admin) { create :admin }
  let!(:assessment) { create :assessment, students_on_role: nil }
  let!(:organisation) { assessment.organisation }
  let!(:location) { create :location, :with_representative, assessment: assessment }
  let!(:representative) { location.representative }
  let!(:owner) { organisation.owner }
  let!(:unauthorised_user) { create :user }

  context 'when an admin is signed in' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    describe '#index' do
      it 'can visit index page' do
        get :index

        expect(response).to be_successful
      end
    end

    describe '#edit' do
      it 'can visit edit page' do
        get :edit, params: { id: organisation.id }

        expect(response).to be_successful
      end
    end

    describe '#update' do
      context "when updating an organisations's owner" do
        it 'works' do
          patch :update, params: { id: organisation.id, organisation: { owner_id: representative.id } }

          expect(response).to redirect_to(admins_organisations_path)
          expect(flash[:notice]).to eq('Organisation was successfully updated.')
          expect(organisation.reload.owner).to eq(representative)
          expect(owner.reload.viewable_organisation).to eq(organisation)
        end

        it 'can return a validation error' do
          patch :update, params: { id: organisation.id, organisation: { owner: nil } }

          expect(response).to have_http_status(422)
          expect(organisation.reload.owner).to_not eq(nil)
        end

        it 'cannot add a user from outside the organisation' do
          patch :update, params: { id: organisation.id, organisation: { owner: unauthorised_user } }

          expect(response).to have_http_status(422)
          expect(organisation.reload.owner).to_not eq(unauthorised_user)
        end

        it 'cannot add a user that already is a permitted viewer of a different organisation' do
          organisation_2 = create :organisation
          representative.update!(viewable_organisation: organisation_2)

          patch :update, params: { id: organisation.id, organisation: { owner: representative.reload } }

          expect(response).to have_http_status(422)
          expect(organisation.reload.owner).to_not eq(representative)
        end

        it 'if a new owner is a representative that has not accepted their position yet then their email is confirmed, and instructions to reset their password are sent' do
          ActionMailer::Base.deliveries.clear
          patch :update, params: { id: organisation.id, organisation: { owner_id: representative.id } }

          expect(response).to redirect_to(admins_organisations_path)
          expect(organisation.reload.owner.confirmed?).to_not eq(nil)

          expect(ActionMailer::Base.deliveries.size).to eq(1)

          expect(organisation.reload.owner).to eq representative
          expect(representative.reload.type).to eq :owner
          expect(representative.confirmed?).to be_truthy

          last_email = ActionMailer::Base.deliveries.last
          expect(last_email.subject).to eq('Reset password instructions')
          expect(last_email.to).to include(representative.email)
        end
      end

      context "when updating an organisation's student_surveys_enabled_at" do
        let!(:student_survey) { FactoryBot.create(:survey, :student) }
        let!(:active_student_survey) { ActiveSurvey.create(survey: student_survey, respondent_type: student_survey.respondent_type) }

        before do
          travel_to Time.now
        end
        # felt like I needed a sanity check!
        it 'does not send the owner an email if the owner is unchanged' do
          ActionMailer::Base.deliveries.clear

          expect {
            patch :update, params: {
              id: organisation.id,
              organisation: {
                owner_id: owner.id,
                student_surveys_enabled: '1',
                students_on_role: '10'
              }
            }
          }.not_to change { ActionMailer::Base.deliveries.size }
        end

        describe 'when student_surveys_enabled is set to 1' do
          it 'expects a students_on_role greater than 0' do
            patch :update, params: {
              id: organisation.id,
              organisation: {
                owner_id: representative.id,
                student_surveys_enabled: '1',
                students_on_role: '10' # only relevant test parameter
              }
            }
            expect(response).to redirect_to(admins_organisations_path)
            expect(flash[:notice]).to eq('Organisation was successfully updated.')
            expect(organisation.reload.current_assessment.reload.students_on_role).to eq(10)
          end

          it 'expects a students_on_role greater than 0' do
            patch :update, params: {
              id: organisation.id,
              organisation: {
                owner_id: representative.id,
                student_surveys_enabled: '1',
                students_on_role: '-10' # only relevant test parameter
              }
            }
            expect(response).to have_http_status(422)
          end

          it 'expects a students_on_role greater than 0' do
            patch :update, params: {
              id: organisation.id,
              organisation: {
                owner_id: representative.id,
                student_surveys_enabled: '1',
                students_on_role: '-10' # only relevant test parameter
              }
            }
            expect(response).to have_http_status(422)
          end

          describe 'student_surveys_enabled is converted to a time when other parameters are fine' do
            it 'converts "1" to Time.now' do
              patch :update, params: {
                id: organisation.id,
                organisation: {
                  owner_id: representative.id,
                  student_surveys_enabled: '1', # only relevant test parameter
                  students_on_role: '1'
                }
              }

              expect(response).to redirect_to(admins_organisations_path)
              expect(flash[:notice]).to eq('Organisation was successfully updated.')
              expect(organisation.reload.student_surveys_enabled_at).to eq(Time.now)
            end

            it 'converts "0" to nil' do
              patch :update, params: {
                id: organisation.id,
                organisation: {
                  owner_id: representative.id,
                  student_surveys_enabled: '0', # only relevant test parameter
                  students_on_role: '1'
                }
              }

              expect(response).to redirect_to(admins_organisations_path)
              expect(flash[:notice]).to eq('Organisation was successfully updated.')
              expect(organisation.reload.student_surveys_enabled_at).to be_nil
            end
          end
        end

        describe 'when student_surveys_enabled is set to 0' do
          it 'does not expect a students_on_role' do
            patch :update, params: {
              id: organisation.id,
              organisation: {
                owner_id: representative.id,
                student_surveys_enabled: '0' # only relevant test parameter
              }
            }
            expect(response).to redirect_to(admins_organisations_path)
            expect(flash[:notice]).to eq('Organisation was successfully updated.')
            expect(organisation.reload.current_assessment.reload.students_on_role).to be_nil
          end

          it 'does not update students_on_role' do
            patch :update, params: {
              id: organisation.id,
              organisation: {
                owner_id: representative.id,
                student_surveys_enabled: '0', # only relevant test parameters
                students_on_role: '10' # only relevant test parameters
              }
            }
            expect(response).to redirect_to(admins_organisations_path)
            expect(flash[:notice]).to eq('Organisation was successfully updated.')
            expect(organisation.reload.current_assessment.reload.students_on_role).to be_nil
          end
        end

        after do
          travel_back
        end
      end

      context 'when updating wonde' do
        context 'when it is valid' do
          it 'it updates the organisation with the new params' do
            patch :update, params: { id: organisation.id, organisation: { owner_id: owner.id, wonde_id: '12345', wonde_enabled: '1', postcode: 'E1 4EJ' } }

            expect(response).to redirect_to(admins_organisations_path)
            expect(flash[:notice]).to eq('Organisation was successfully updated.')
            expect(organisation.reload.wonde_id).to eq('12345')
            expect(organisation.reload.wonde_enabled).to eq(true)
            expect(organisation.reload.postcode).to eq('E1 4EJ')
          end
        end

        context 'when wonde is enabled but no wonde_id is provided' do
          it 'is unprocessable' do
            patch :update, params: { id: organisation.id, organisation: { owner_id: owner.id, wonde_id: '', wonde_enabled: '1', postcode: 'E1 4EJ' } }

            expect(response).to have_http_status(422)
          end
        end
      end
    end

    describe '#sync_with_wonde' do
      context 'when the organisation is successfully synced with Wonde' do
        it 'redirects to the edit page with a notice' do
          allow_any_instance_of(Utilities::SyncWithWonde).to receive(:call).and_return({ success: true, message: 'Organisation was successfully synced with Wonde.' })

          get :sync_with_wonde, params: { id: organisation.id, organisation: { wonde_id: '12345' } }

          expect(response).to redirect_to(edit_admins_organisation_path(organisation))
          expect(flash[:notice]).to eq('Organisation was successfully synced with Wonde.')
        end
      end

      context 'when the organisation is not successfully synced with Wonde' do
        it 'redirects to the edit page with an alert' do
          allow_any_instance_of(Utilities::SyncWithWonde).to receive(:call).and_return({ success: false, message: 'Error: 404 - Not Found' })

          get :sync_with_wonde, params: { id: organisation.id, organisation: { wonde_id: '' } }

          expect(response).to have_http_status(302)
          expect(flash[:alert]).to eq('Error: 404 - Not Found')
        end
      end
    end
  end

  context 'when a non-admin user is signed in' do
    before do
      sign_in owner
      owner.update(last_otp_at: Time.now)
    end

    describe '#index' do
      it 'cannot visit index page' do
        get :index

        expect(response).to redirect_to new_admin_session_url
        expect(flash[:alert]).to eq('You need to sign in or sign up before continuing.')
      end
    end

    describe '#edit' do
      it 'cannot visit edit page' do
        get :edit, params: { id: organisation.id }

        expect(response).to redirect_to new_admin_session_url
        expect(flash[:alert]).to eq('You need to sign in or sign up before continuing.')
      end
    end

    describe '#update' do
      context "when updating an organisations's owner" do
        it 'does not work' do
          patch :update, params: { id: organisation.id, organisation: { owner_id: representative.id } }

          expect(response).to redirect_to new_admin_session_url
          expect(flash[:alert]).to eq('You need to sign in or sign up before continuing.')
          expect(organisation.reload.owner).to eq(owner)
          expect(owner.reload.viewable_organisation).to eq(nil)
        end
      end
    end
  end
end
