require 'rails_helper'

RSpec.describe StudentSurveysController do
  let!(:organisation) { create(:organisation, :with_student_surveys_enabled, name: 'test') }
  let!(:survey) { create(:survey, :student) }
  let!(:section) { create(:section, :student, survey: survey) }
  let!(:assessment) { create(:assessment, :employee_assessment_processed, organisation: organisation, student_survey: survey) }
  let!(:active_student_survey) { ActiveSurvey.create(survey: survey, respondent_type: :student) }

  describe 'POST #create' do
    context 'with locations' do
      let!(:location) { create(:location, assessment: assessment) }

      before do
        # Launch student survey and create a student survey for an assessment
        # Student survey is usually created during the registration / membership renewal,
        # But this covers the case of assessments that are lauching the Student Survey
        # in the middle of their membership
        assessment.launch_student_survey!
      end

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

        # student is related to s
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
end
