require 'rails_helper'

RSpec.describe Assessments::SurveyResults::QuestionsController do
  let!(:answer) { create(:answer, :likert) }
  let!(:question) { answer.question }
  let!(:assessment) { answer.submission.assessment }
  let(:unauthorised_user) { FactoryBot.create :user, :confirmed }

  context 'signed in user is not the organisation owner' do
    it 'denies access to filter_demographics' do
      sign_in unauthorised_user

      get :filter_demographics, params: { assessment_id: assessment.id, survey_type: 'staff', question_id: question.id }
      expect(flash[:alert]).to include 'must be signed in as the owner of an organisation'
      expect(response).to redirect_to(root_path)
    end
  end

  context 'authorised user' do
    it 'successfully gets filter_demographics' do
      # arrange
      assessment.representative_survey = question.section.survey
      assessment.transition_to! :setting_up
      answer.submission.update!(assessment: assessment, submitted_at: Time.now)
      answer.answer_value.update!(chosen_option: :agree)
      answer.question.section.update(survey: assessment.employee_survey)
      assessment.transition_to! :self_assessment_launched
      assessment.transition_to! :self_assessment_closed
      assessment.transition_to! :employee_assessment_launched
      assessment.transition_to! :employee_assessment_closed
      ProcessAssessmentWorker.new.perform(assessment.id)
      sign_in assessment.organisation.owner

      # act
      get :filter_demographics, params: { assessment_id: assessment.id, survey_type: 'staff', question_id: question.id }

      # assert
      expect(response).to be_successful
    end
  end
end
