require 'rails_helper'

RSpec.describe Admins::ActiveSurveysController do
  let!(:admin) { FactoryBot.create :admin }
  let!(:user) { FactoryBot.create :user }
  let!(:business_representative_survey) { FactoryBot.create(:survey, :business, :representative) }
  let!(:business_employee_survey) { FactoryBot.create(:survey, :business, :employee) }
  let!(:education_representative_survey) { FactoryBot.create(:survey, :school, :representative) }
  let!(:education_employee_survey) { FactoryBot.create(:survey, :school, :employee) }

  context "when an admin is signed in" do
    before do
      sign_in admin
      admin.update(last_otp_at: Time.now)
    end

    it "can load active survey index" do
      get :index
      expect(response).to be_successful
    end

    context "with no currently active surveys" do
      it "can create active surveys" do
        expect {
          patch :update_all, params: {
            active_business_representative: business_representative_survey.id,
            active_business_employee: business_employee_survey.id,
            active_education_representative: education_representative_survey.id,
            active_education_employee: education_employee_survey.id
          }
        }.to change {
          ActiveSurvey.count
        }.from(0).to(4)
      end

      it "can display error if update all fails" do
        expect {
          patch :update_all
        }.to_not change {
          ActiveSurvey.count
        }
        expect(flash.now[:alert]).to include('Oops, something went wrong. Please try again')
      end
    end

    context "with active surveys set" do
      let!(:business_representative_active_survey) { ActiveSurvey.create(survey: business_representative_survey, organisation_type: :business, respondent_type: :representative) }
      let!(:business_employee_active_survey) { ActiveSurvey.create(survey: business_employee_survey, organisation_type: :business, respondent_type: :employee) }
      let!(:education_representative_active_survey) { ActiveSurvey.create(survey: education_representative_survey, organisation_type: :school, respondent_type: :representative) }
      let!(:education_employee_active_survey) { ActiveSurvey.create(survey: education_employee_survey, organisation_type: :school, respondent_type: :employee) }

      let!(:new_business_representative_survey) { FactoryBot.create(:survey, :business, :representative) }
      let!(:new_business_employee_survey) { FactoryBot.create(:survey, :business, :employee) }
      let!(:new_education_representative_survey) { FactoryBot.create(:survey, :school, :representative) }
      let!(:new_education_employee_survey) { FactoryBot.create(:survey, :school, :employee) }

      it "can update active surveys" do
        expect {
          patch :update_all, params: {
            active_business_representative: new_business_representative_survey.id,
            active_business_employee: new_business_employee_survey.id,
            active_education_representative: new_education_representative_survey.id,
            active_education_employee: new_education_employee_survey.id
          }
        }.to change { ActiveSurvey.business.representative.first.survey }
          .from(business_representative_survey).to(new_business_representative_survey)
        .and change { ActiveSurvey.business.employee.first.survey }
          .from(business_employee_survey).to(new_business_employee_survey)
        .and change { ActiveSurvey.school.representative.first.survey }
          .from(education_representative_survey).to(new_education_representative_survey)
        .and change { ActiveSurvey.school.employee.first.survey }
          .from(education_employee_survey).to(new_education_employee_survey)
      end

      it "can display error if update all fails" do
        expect {
          patch :update_all
        }.to_not change {
          ActiveSurvey.count
        }
        expect(flash.now[:alert]).to include('Oops, something went wrong. Please try again')
      end
    end
  end

  context "when not signed in" do
    before do
      sign_out admin
    end

    it "should not load active survey index" do
      get :index

      expect(response).to redirect_to(new_admin_session_path)
    end
  end

  context "when a non admin user is signed in" do
    before do
      sign_in user
    end

    it "should not load active survey index" do
      get :index

      expect(response).to redirect_to(new_admin_session_path)
    end
  end
end
