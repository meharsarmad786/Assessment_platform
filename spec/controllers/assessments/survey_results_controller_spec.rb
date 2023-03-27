require 'rails_helper'

RSpec.describe Assessments::SurveyResultsController do
  let(:unauthorised_user) { FactoryBot.create :user, :confirmed }

  context 'Staff Results' do
    let!(:answer) { create(:answer, :likert) }
    let!(:question) { answer.question }
    let!(:assessment) { answer.submission.assessment }

    before do
      assessment.representative_survey = question.section.survey
      assessment.transition_to! :setting_up
      # close the assessment
      answer.submission.update!(assessment: assessment, submitted_at: Time.now)
      answer.answer_value.update!(chosen_option: :agree)
      answer.question.section.update(survey: assessment.employee_survey)
      assessment.transition_to! :self_assessment_launched
      assessment.transition_to! :self_assessment_closed
      assessment.transition_to! :employee_assessment_launched
      assessment.transition_to! :employee_assessment_closed
      ProcessAssessmentWorker.new.perform(assessment.id)
    end

    context 'signed in user is not the organisation owner' do
      it 'denies access to index' do
        sign_in unauthorised_user

        get :index, params: { assessment_id: assessment.id, survey_type: 'staff' }
        expect(flash[:alert]).to include 'must be signed in as the owner of an organisation'
        expect(response).to redirect_to(root_path)
      end
    end

    context "trying to view someone else's results" do
      let!(:assessment_2) { FactoryBot.create :assessment }

      it 'does not work' do
        sign_in assessment_2.organisation.owner

        expect { get :index, params: { assessment_id: assessment.id, survey_type: 'staff' } }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'authorised user' do
      it 'successfully shows index' do
        sign_in assessment.organisation.owner
        get :index, params: { assessment_id: assessment.id, survey_type: 'staff' }

        expect(response).to be_successful
      end
    end
  end

  context 'Student Results' do
    let!(:answer) { create(:answer, :student_likert) }
    let!(:assessment) { answer.submission.assessment }
    let!(:survey) { answer.question.section.survey }

    before do
      assessment.organisation.enable_student_surveys!
      assessment.update!(student_survey: survey)

      assessment.transition_to! :setting_up
      assessment.transition_to! :self_assessment_launched
      assessment.transition_to! :self_assessment_closed
      assessment.transition_to! :employee_assessment_launched
      assessment.transition_to! :employee_assessment_closed
      assessment.transition_to! :employee_assessment_processed

      assessment.launch_student_survey!
      answer.submission.update(submitted_at: Time.now)

      Sidekiq::Testing.inline! do
        assessment.close_student_survey!
        assessment.reload
      end
    end

    context 'signed in user is not the organisation owner' do
      it 'denies access to index' do
        sign_in unauthorised_user

        get :index, params: { assessment_id: assessment.id, survey_type: 'student' }
        expect(flash[:alert]).to include 'must be signed in as the owner of an organisation'
        expect(response).to redirect_to(root_path)
      end
    end

    context "trying to view someone else's results" do
      let!(:assessment_2) { FactoryBot.create :assessment }

      it 'does not work' do
        sign_in assessment_2.organisation.owner

        expect { get :index, params: { assessment_id: assessment.id, survey_type: 'student' } }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'authorised user' do
      it 'successfully shows index' do
        sign_in assessment.organisation.owner
        get :index, params: { assessment_id: assessment.id, survey_type: 'student' }

        expect(response).to be_successful
      end
    end
  end
end
