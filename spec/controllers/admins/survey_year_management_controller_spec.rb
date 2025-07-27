require 'rails_helper'

RSpec.describe Admins::SurveyYearManagementController, type: :controller do
  let!(:admin) { create(:admin) }
  let!(:representative_survey) { create(:survey, :representative, name: '2024/2025 Self Assessment') }
  let!(:employee_survey) { create(:survey, :employee, name: '2024/2025 Staff Survey') }
  let!(:active_representative) { create(:active_survey, survey: representative_survey, respondent_type: :representative) }
  let!(:active_employee) { create(:active_survey, survey: employee_survey, respondent_type: :employee) }

  before do
    sign_in admin
    admin.update(last_otp_at: Time.now)
  end

  describe 'GET #index' do
    it 'returns http success' do
      get :index
      expect(response).to be_successful
    end

    it 'assigns current active surveys' do
      get :index
      expect(assigns(:current_active_surveys)).to include(active_representative, active_employee)
    end

    it 'assigns all surveys' do
      get :index
      expect(assigns(:all_surveys)).to include(representative_survey, employee_survey)
    end
  end

  describe 'POST #duplicate_for_new_year' do
    it 'duplicates surveys for the new year' do
      expect {
        post :duplicate_for_new_year, params: { target_year: 2025 }
      }.to change(Survey, :count).by(2)
    end

    it 'redirects with success message' do
      post :duplicate_for_new_year, params: { target_year: 2025 }
      expect(response).to redirect_to(admins_survey_year_management_index_path)
      expect(flash[:notice]).to include('Successfully duplicated 2 surveys for 2025/2026')
    end

    it 'handles errors gracefully' do
      allow(Utilities::SurveyYearTransition).to receive(:call).and_raise('Test error')
      
      post :duplicate_for_new_year
      expect(response).to redirect_to(admins_survey_year_management_index_path)
      expect(flash[:alert]).to include('Error duplicating surveys')
    end
  end

  describe 'POST #activate_surveys' do
    it 'activates selected surveys' do
      expect {
        post :activate_surveys, params: { survey_ids: [representative_survey.id] }
      }.to change(ActiveSurvey, :count).by(-1) # Deactivates all, then activates 1
    end

    it 'redirects with success message' do
      post :activate_surveys, params: { survey_ids: [representative_survey.id] }
      expect(response).to redirect_to(admins_survey_year_management_index_path)
      expect(flash[:notice]).to include('Successfully activated 1 surveys')
    end

    it 'shows error when no surveys selected' do
      post :activate_surveys, params: { survey_ids: [] }
      expect(response).to redirect_to(admins_survey_year_management_index_path)
      expect(flash[:alert]).to include('Please select at least one survey to activate')
    end
  end

  describe 'DELETE #destroy' do
    let!(:deletable_survey) { create(:survey, :representative, name: 'Deletable Survey') }

    it 'deletes a survey that is not in use' do
      expect {
        delete :destroy, params: { id: deletable_survey.id }
      }.to change(Survey, :count).by(-1)
    end

    it 'redirects with success message' do
      delete :destroy, params: { id: deletable_survey.id }
      expect(response).to redirect_to(admins_survey_year_management_index_path)
      expect(flash[:notice]).to include('Survey \'Deletable Survey\' has been deleted')
    end

    it 'shows special message when deleting active survey' do
      create(:active_survey, survey: deletable_survey, respondent_type: :representative)
      
      delete :destroy, params: { id: deletable_survey.id }
      expect(flash[:notice]).to include('This survey was active and has been deactivated')
    end

    context 'when survey is in use' do
      let!(:organisation) { create(:organisation) }
      let!(:assessment) { create(:assessment, organisation: organisation) }
      let!(:assessment_survey) { create(:assessment_survey, assessment: assessment, survey: representative_survey) }

      it 'prevents deletion of survey used by assessments' do
        expect {
          delete :destroy, params: { id: representative_survey.id }
        }.not_to change(Survey, :count)
      end

      it 'shows error message' do
        delete :destroy, params: { id: representative_survey.id }
        expect(flash[:alert]).to include('Cannot delete survey')
        expect(flash[:alert]).to include('because it is being used by existing assessments')
      end
    end

    context 'when survey has responses' do
      let!(:section) { create(:section, survey: representative_survey) }
      let!(:question) { create(:question, section: section) }
      let!(:answer) { create(:answer, question: question) }

      it 'prevents deletion of survey with responses' do
        expect {
          delete :destroy, params: { id: representative_survey.id }
        }.not_to change(Survey, :count)
      end

      it 'shows error message' do
        delete :destroy, params: { id: representative_survey.id }
        expect(flash[:alert]).to include('Cannot delete survey')
        expect(flash[:alert]).to include('because it has existing responses')
      end
    end

    it 'handles errors gracefully' do
      allow_any_instance_of(Survey).to receive(:destroy).and_raise('Test error')
      
      delete :destroy, params: { id: deletable_survey.id }
      expect(flash[:alert]).to include('Error deleting survey')
    end
  end
end 