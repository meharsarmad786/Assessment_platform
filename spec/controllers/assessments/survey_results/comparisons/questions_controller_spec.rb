require 'rails_helper'

RSpec.describe Assessments::SurveyResults::Comparisons::QuestionsController do
  let!(:answer) { create(:answer, :likert) }
  let!(:question) { answer.question }
  let!(:assessment) { answer.submission.assessment }
  let(:unauthorised_user) { FactoryBot.create :user, :confirmed }

  context 'for an unauthorised user' do
    it 'denies access to filter_demographics' do
      sign_in unauthorised_user

      get :filter_demographics, params: { assessment_id: assessment.id, survey_type: 'staff', question_id: question.id }
      expect(flash[:alert]).to include 'You must be signed in as the owner or viewer of an organisation in order to view assessment results'
      expect(response).to redirect_to(root_path)
    end
  end
end
