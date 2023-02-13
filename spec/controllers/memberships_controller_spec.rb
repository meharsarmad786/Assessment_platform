require 'rails_helper'

RSpec.describe MembershipsController, type: :controller do
  describe 'POST #create' do
    context 'number of staff validation' do
      context 'if not a number' do
        let(:params) { { num_of_respondents: 'Not a number' } }

        it 'shows a helpful flash message' do
          post :create, params: params
          expect(flash[:alert]).to include('The number of staff must be a whole number.')
        end

        it 'shows redirect to the new_membership_path' do
          post :create, params: params
          expect(response).to redirect_to(new_membership_path)
        end
      end

      context 'if not a positive number' do
        let(:params) { { num_of_respondents: 0 } }

        it 'shows a helpful flash message' do
          post :create, params: params
          expect(flash[:alert]).to include('The number of staff must be 1 or greater')
        end

        it 'shows redirect to the new_membership_path' do
          post :create, params: params
          expect(response).to redirect_to(new_membership_path)
        end
      end
    end

    context 'number of students validation' do
      context 'when student surveys are not selected' do
        let(:params) {
          {
            wants_student_surveys: 'false',
            students_on_role: 'not a number',
            num_of_respondents: '1'
          }
        }

        it 'there is no validation for it' do
          post :create, params: params

          expect(flash[:alert]).to eq nil
        end

        it 'the number of students is not passed on further down to registrations controller' do
          post :create, params: params

          params_without_number_of_students = {
            wants_student_surveys: 'false',
            num_of_respondents: '1'
          }

          expect(response).to redirect_to(new_user_registration_path(params_without_number_of_students))
        end
      end

      context 'when student survey is selected' do
        context 'if the submitted number of students is not a number' do
          let(:params) {
            {
              wants_student_surveys: 'true',
              students_on_role: 'toast',
              num_of_respondents: '1'
            }
          }

          it 'shows a helpful flash message' do
            post :create, params: params
            expect(flash[:alert]).to include('The number of students must be a whole number.')
          end

          it 'shows redirect to the new_membership_path' do
            post :create, params: params
            expect(response).to redirect_to(new_membership_path)
          end
        end

        context 'if the submitted number of students is not a positive number' do
          let(:params) {
            {
              wants_student_surveys: 'true',
              students_on_role: '0',
              num_of_respondents: '1'
            }
          }

          it 'shows a helpful flash message' do
            post :create, params: params
            expect(flash[:alert]).to include('The number of students must be 1 or greater')
          end

          it 'shows redirect to the new_membership_path' do
            post :create, params: params
            expect(response).to redirect_to(new_membership_path)
          end
        end

        context 'when if the submitted number of students is valid' do
          let(:params) {
            {
              wants_student_surveys: 'true',
              students_on_role: '1',
              num_of_respondents: '1'
            }
          }

          it 'redirects to the new_user_registration_path and includes number of students in the params' do
            post :create, params: params
            expect(response).to redirect_to(new_user_registration_path(params))
          end
        end
      end
    end
  end

  describe 'POST #renew_create' do
    let(:organisation) { create :organisation }
    let(:representative_survey) { create(:survey, :representative) }
    let(:staff_survey) { create(:survey, :employee) }
    let(:student_survey) { create :survey, :student, :published }
    let!(:representative_active_survey) { ActiveSurvey.create(survey: representative_survey, respondent_type: :representative) }
    let!(:staff_active_survey) { ActiveSurvey.create(survey: staff_survey, respondent_type: :employee) }
    let!(:student_active_survey) { ActiveSurvey.create(survey: student_survey, respondent_type: :student) }

    context 'number of staff validation' do
      context 'if not a number' do
        let(:params) { { num_of_respondents: 'Not a number', organisation_id: organisation.id } }

        it 'shows a helpful flash message' do
          post :renew_create, params: params
          expect(flash[:alert]).to include('The number of staff must be a whole number.')
        end

        it 'shows redirect to the new_membership_path' do
          post :renew_create, params: params
          expect(response).to redirect_to(renew_membership_path)
        end
      end

      context 'if not a positive number' do
        let(:params) { { num_of_respondents: 0, organisation_id: organisation.id } }

        it 'shows a helpful flash message' do
          post :renew_create, params: params
          expect(flash[:alert]).to include('The number of staff must be 1 or greater')
        end

        it 'shows redirect to the new_membership_path' do
          post :renew_create, params: params
          expect(response).to redirect_to(renew_membership_path)
        end
      end
    end

    context 'number of students validation' do
      context 'if student surveys have been selected' do
        context 'if not a number' do
          let(:params) {
            {
              wants_student_surveys: 'true',
              students_on_role: 'Not a number',
              num_of_respondents: '1',
              organisation_id: organisation.id
            }
          }

          it 'shows a helpful flash message' do
            post :renew_create, params: params
            expect(flash[:alert]).to include('The number of students must be a whole number.')
          end

          it 'shows redirect to the new_membership_path' do
            post :renew_create, params: params
            expect(response).to redirect_to(renew_membership_path)
          end
        end

        context 'if not a positive number' do
          let(:params) {
            {
              wants_student_surveys: 'true',
              students_on_role: '0',
              num_of_respondents: '1',
              organisation_id: organisation.id
            }
          }

          it 'shows a helpful flash message' do
            post :renew_create, params: params
            expect(flash[:alert]).to include('The number of students must be 1 or greater')
          end

          it 'shows redirect to the new_membership_path' do
            post :renew_create, params: params
            expect(response).to redirect_to(renew_membership_path)
          end
        end
      end

      context 'if student surveys have not been selected' do
        let(:params) {
          {
            wants_student_surveys: 'false',
            students_on_role: 'Not a number',
            num_of_respondents: '1',
            organisation_id: organisation.id
          }
        }

        it 'there is no validation for it' do
          post :renew_create, params: params

          expect(flash[:alert]).to eq nil
        end
      end
    end

    context 'without student surveys selected' do
      let(:params) {
        {
          wants_student_surveys: 'false',
          students_on_role: 'Not a number',
          num_of_respondents: '1',
          organisation_id: organisation.id
        }
      }

      it 'the organisation does not get a student_surveys_enabled_at timestamp' do
        expect do
          post :renew_create, params: params
        end.not_to change { organisation.reload.student_surveys_enabled_at }
        expect(organisation.student_surveys_enabled_at).to eq nil
      end

      it 'the assessment does not save a students_on_role value' do
        post :renew_create, params: params
        expect(organisation.reload.assessments.last.students_on_role).to eq nil
      end

      it 'the assessment has Representative, Staff and Student Surveys' do
        post :renew_create, params: params
        expect(organisation.reload.assessments.last.representative_survey).to eq representative_active_survey.survey
        expect(organisation.reload.assessments.last.employee_survey).to eq staff_active_survey.survey
        expect(organisation.reload.assessments.last.student_survey).to eq student_active_survey.survey
      end
    end

    context 'with student surveys selected' do
      let(:params) {
        {
          wants_student_surveys: 'true',
          students_on_role: '1',
          num_of_respondents: '1',
          organisation_id: organisation.id
        }
      }

      it 'the organisation gets a student_surveys_enabled_at timestamp' do
        expect do
          post :renew_create, params: params
        end.to change { organisation.reload.student_surveys_enabled_at }
        expect(organisation.student_surveys_enabled_at).to_not eq nil
      end

      it 'the assessment gets a students_on_role value' do
        post :renew_create, params: params
        expect(organisation.reload.assessments.last.students_on_role).to eq 1
      end

      it 'the assessment has Representative, Staff and Student Surveys' do
        post :renew_create, params: params
        expect(organisation.reload.assessments.last.representative_survey).to eq representative_active_survey.survey
        expect(organisation.reload.assessments.last.employee_survey).to eq staff_active_survey.survey
        expect(organisation.reload.assessments.last.student_survey).to eq student_active_survey.survey
      end
    end
  end
end
