require 'rails_helper'

RSpec.describe StudentSurveysController do
  let!(:organisation) { create(:organisation, :with_student_surveys_enabled, name: 'test') }
  let!(:survey) { create(:survey, :student) }
  let!(:section) { create(:section, :student, survey: survey) }
  let!(:assessment) { create(:assessment, :employee_assessment_processed, organisation: organisation, student_survey: survey) }
  let!(:active_student_survey) { ActiveSurvey.create(survey: survey, respondent_type: :student) }

  before do
    # Launch student survey and create a student survey for an assessment
    # Student survey is usually created during the registration / membership renewal,
    # But this covers the case of assessments that are lauching the Student Survey
    # in the middle of their membership
    assessment.launch_student_survey!
  end

  describe 'POST #create' do
    context 'with locations' do
      let!(:location) { create(:location, assessment: assessment) }

      it 'works: redirects to a correct Section and Survey' do
        post :create, params: {
          location_id: location.id,
          organisation_id: organisation
        }

        student_survey = Student.last.student_surveys.last

        expect(response).to redirect_to student_survey_section_path(student_survey, section.number)
      end

      it 'creates a new Student' do
        expect do
          post :create, params: {
            location_id: location.id,
            organisation_id: organisation
          }
        end.to change { Student.count }.by(1)

        expect(Student.last.organisation).to eq organisation
      end

      it 'creates a StudentSurvey associated to a new Student' do
        expect do
          post :create, params: {
            location_id: location.id,
            organisation_id: organisation.id
          }
        end.to change { StudentSurvey.count }.by(1)

        expect(StudentSurvey.last.student).to eq Student.last
      end

      it 'creates a Submission with correct StudentSurvey, Location and Assessment' do
        expect do
          post :create, params: {
            location_id: location.id,
            organisation_id: organisation.id
          }
        end.to change { Submission.count }.by(1)

        expect(Submission.last.result).to eq StudentSurvey.last
        expect(Submission.last.location).to eq location
        expect(Submission.last.assessment).to eq assessment
      end
    end

    context 'without locations' do
      before do
        assessment.update(student_survey: section.survey)
        assessment.launch_student_survey!
      end

      it 'works: redirects to a correct Section and Survey' do
        post :create, params: {
          location_id: nil,
          organisation_id: organisation.id
        }

        student_survey = Student.last.student_surveys.last

        expect(response).to redirect_to student_survey_section_path(student_survey, section.number)
      end

      it 'creates a Submission with correct StudentSurvey and Assessment' do
        expect do
          post :create, params: {
            location_id: nil,
            organisation_id: organisation.id
          }
        end.to change { Submission.count }.by(1)

        expect(Submission.last.location).to eq nil
        expect(Submission.last.result).to eq StudentSurvey.last
        expect(Submission.last.assessment).to eq assessment
      end
    end
  end

  describe 'PATCH #update' do
    let(:student_survey) { create :student_survey }
    let!(:submission) { create :submission, :student, assessment: assessment, result: student_survey }
    let(:student) { student_survey.student }

    before do
      student.update(organisation: organisation)
      student_survey.reload
    end

    let(:params) do
      {
        id: student_survey.id,
        student_survey: {
          sex: 'prefer_not_to_say',
          ethnic_group: 'prefer_not_to_say',
          identifies_disability_as: 'prefer_not_to_say',
          religion: 'prefer_not_to_say',
          age_group: 'prefer_not_to_say',
          parental_status: 'prefer_not_to_say',
          single_parent: 'prefer_not_to_say',
          socio_economic_status: 'prefer_not_to_say'
        }
      }
    end

    context 'if the record is invalid' do
      before do
        allow_any_instance_of(StudentSurvey)
          .to receive(:update!)
          .and_raise(ActiveRecord::RecordInvalid)
      end

      it 'returns an error' do
        patch :update, params: params
        expect(flash[:alert]).to include('Oops! Something went wrong submitting your assessment. Please try again.')
      end
    end

    context 'if params are incomplete' do
      let(:incomplete_params) do
        {
          id: student_survey.id,
          student_survey: {
            sex: 'prefer_not_to_say'
          }
        }
      end

      it 'returns an error' do
        patch :update, params: incomplete_params
        expect(flash.now[:alert]).to include('Please complete all the questions')
      end
    end

    context 'on a successful submission' do
      it 'updates the record' do
        expect(student_survey.sex).to eq 'boy'
        expect(student_survey.ethnic_group).to eq 'other_arab'
        expect(student_survey.identifies_disability_as).to eq 'physical'
        expect(student_survey.religion).to eq 'none'
        expect(student_survey.age_group).to eq 'group_a'
        expect(student_survey.parental_status).to eq 'carer'
        expect(student_survey.single_parent).to eq 'yes'
        expect(student_survey.socio_economic_status).to eq 'never_lower'

        patch :update, params: params

        student_survey.reload
        expect(student_survey.sex).to eq 'prefer_not_to_say'
        expect(student_survey.ethnic_group).to eq 'prefer_not_to_say'
        expect(student_survey.identifies_disability_as).to eq 'prefer_not_to_say'
        expect(student_survey.religion).to eq 'prefer_not_to_say'
        expect(student_survey.age_group).to eq 'prefer_not_to_say'
        expect(student_survey.parental_status).to eq 'prefer_not_to_say'
        expect(student_survey.single_parent).to eq 'prefer_not_to_say'
        expect(student_survey.socio_economic_status).to eq 'prefer_not_to_say'
      end

      it 'marks the submission as submitted' do
        expect(submission.submitted_at).to eq nil

        patch :update, params: params

        expect(submission.reload.submitted_at).to_not eq nil
      end

      it 'redirects to thank you page for students' do
        patch :update, params: params

        expect(response).to redirect_to thank_you_student_path
      end
    end
  end
end
