require 'rails_helper'

RSpec.describe MembershipsController do
  describe 'POST #create' do
    context 'number of staff validation' do
      context 'if not a number' do
        let(:params) { { num_of_respondents: 'Not a number' } }

        it 'shows a helpful flash message' do
          patch :create, params: params
          expect(flash[:alert]).to include('The number of staff must be a whole number.')
        end

        it 'shows redirect to the new_membership_path' do
          patch :create, params: params
          expect(response).to redirect_to(new_membership_path)
        end
      end

      context 'if not a positive number' do
        let(:params) { { num_of_respondents: 0 } }

        it 'shows a helpful flash message' do
          patch :create, params: params
          expect(flash[:alert]).to include('The number of staff must be 1 or greater')
        end

        it 'shows redirect to the new_membership_path' do
          patch :create, params: params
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
          patch :create, params: params

          expect(flash[:alert]).to eq nil
        end

        it 'the number of students is not passed on further down to registrations controller' do
          patch :create, params: params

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
            patch :create, params: params
            expect(flash[:alert]).to include('The number of students must be a whole number.')
          end

          it 'shows redirect to the new_membership_path' do
            patch :create, params: params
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
            patch :create, params: params
            expect(flash[:alert]).to include('The number of students must be 1 or greater')
          end

          it 'shows redirect to the new_membership_path' do
            patch :create, params: params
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
            patch :create, params: params
            expect(response).to redirect_to(new_user_registration_path(params))
          end
        end
      end
    end
  end

  describe 'POST #renew_create' do
    # TODO: amend MembershipsController#renew_create
  end
end
