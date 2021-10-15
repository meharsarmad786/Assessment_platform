require 'rails_helper'

RSpec.describe Assessments::EmployeeResultsController do
  let!(:answer) { create(:answer, :likert) }
  let!(:question) { answer.question }
  let!(:assessment) { answer.submission.assessment }
  let(:unauthorised_user) { FactoryBot.create :user, :confirmed }

  before do
    assessment.representative_survey = question.section.survey
    assessment.transition_to! :setting_up
  end

  context 'signed in user is not the organisation owner' do
    it 'denies access to index' do
      sign_in unauthorised_user

      get :index, params: { assessment_id: assessment.id }
      expect(flash[:alert]).to include 'must be signed in as the owner of an organisation'
      expect(response).to redirect_to(root_path)
    end

    it 'denies access to filtered_demographics' do
      sign_in unauthorised_user

      patch :filtered_demographics, params: { assessment_id: assessment.id, question_id: question.id }
      expect(flash[:alert]).to include 'must be signed in as the owner of an organisation'
      expect(response).to redirect_to(root_path)
    end
  end

  context "trying to view someone else's results" do
    let!(:assessment_2) { FactoryBot.create :assessment }

    it 'does not work' do
      sign_in assessment_2.organisation.owner

      expect { get :index, params: { assessment_id: assessment.id } }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  context 'authorised user' do
    it 'successfully shows index' do
      sign_in assessment.organisation.owner
      get :index, params: { assessment_id: assessment.id }

      expect(response).to be_successful
    end

    it 'successfully patches filtered_demographics' do
      sign_in assessment.organisation.owner
      patch :filtered_demographics, params: { assessment_id: assessment.id, question_id: question.id }

      expect(response).to be_successful
    end
  end
end
