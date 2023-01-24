require 'rails_helper'

RSpec.describe Admins::ActiveSurveysController do
  let!(:admin) { FactoryBot.create :admin }
  let!(:user) { FactoryBot.create :user }
  let!(:representative_survey) { FactoryBot.create(:survey, :representative) }
  let!(:employee_survey) { FactoryBot.create(:survey, :employee) }
  let!(:student_survey) { FactoryBot.create(:survey, :student) }

  context 'when an admin is signed in' do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    it 'can load active survey index' do
      get :index
      expect(response).to be_successful
    end

    context 'with no currently active surveys' do
      it 'can create active surveys' do
        expect {
          patch :update_all, params: {
            active_representative: representative_survey.id,
            active_employee: employee_survey.id,
            active_student: student_survey.id,
          }
        }.to change {
          ActiveSurvey.count
        }.from(0).to(3)
      end

      it 'can display error if update all fails' do
        expect {
          patch :update_all
        }.to_not change {
          ActiveSurvey.count
        }
        expect(flash.now[:alert]).to include('Oops, something went wrong. Please try again')
      end

      it 'cannot set a survey to the wrong respondent type' do
        expect {
          patch :update_all, params: {
            active_representative: employee_survey.id,
            active_employee: student_survey.id,
            active_student: representative_survey.id,
          }
        }.to_not change {
          ActiveSurvey.count
        }
        expect(flash.now[:alert]).to include('Oops, something went wrong. Please try again')
      end
    end

    context 'with active surveys already set' do
      let!(:representative_active_survey) { ActiveSurvey.create(survey: representative_survey, respondent_type: :representative) }
      let!(:employee_active_survey) { ActiveSurvey.create(survey: employee_survey, respondent_type: :employee) }
      let!(:student_active_survey) { ActiveSurvey.create(survey: student_survey, respondent_type: :student) }
      let!(:new_representative_survey) { FactoryBot.create(:survey, :representative) }
      let!(:new_employee_survey) { FactoryBot.create(:survey, :employee) }
      let!(:new_student_survey) { FactoryBot.create(:survey, :student) }

      it 'can update active surveys' do
        expect {
          patch :update_all, params: {
            active_representative: new_representative_survey.id,
            active_employee: new_employee_survey.id,
            active_student: new_student_survey.id
          }
        }.to change { ActiveSurvey.representative.first.survey }
          .from(representative_survey)
          .to(new_representative_survey)
          .and change { ActiveSurvey.employee.first.survey }
          .from(employee_survey)
          .to(new_employee_survey)
          .and change { ActiveSurvey.student.first.survey }
          .from(student_survey)
          .to(new_student_survey)
      end

      it 'can display error if update all fails' do
        patch :update_all

        expect(flash.now[:alert]).to include('Oops, something went wrong. Please try again')
      end
    end
  end

  context 'when not signed in' do
    before do
      sign_out admin
    end

    it 'should not load active survey index' do
      get :index

      expect(response).to redirect_to(new_admin_session_path)
    end
  end

  context 'when a non admin user is signed in' do
    before do
      sign_in user
    end

    it 'should not load active survey index' do
      get :index

      expect(response).to redirect_to(new_admin_session_path)
    end
  end
end
