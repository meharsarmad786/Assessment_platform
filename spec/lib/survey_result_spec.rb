require 'rails_helper'

RSpec.describe 'SurveyResult', type: :unit do
  let!(:assessment) { create :assessment, :with_student_survey }

  describe '#self.valid_types' do
    it 'returns array of valid survey result type' do
      valid_types = SurveyResult.valid_types

      expect(valid_types).to include('staff')
      expect(valid_types).to include('student')
    end
  end

  context 'with a staff survey result' do
    let(:survey_result) { SurveyResult.new(assessment, 'staff') }

    describe '#survey_type' do
      it 'returns the survey type as a sym' do
        expect(survey_result.survey_type).to eq(:staff)
      end
    end

    describe '#filterable_demographics' do
      it 'returns an array of filterable staff survey demographics' do
        filterable_demographics = survey_result.demographics_filterable.keys

        expect(filterable_demographics).to eq(StaffSurvey.demographics_filterable.keys)
      end
    end

    describe '#all_demographics' do
      it 'returns an array of staff survey demographics' do
        all_demographics = survey_result.all_demographics.keys

        expect(all_demographics).to eq(StaffSurvey.all_demographics.keys)
      end
    end

    describe '#survey' do
      it 'returns the employee survey' do
        expect(survey_result.survey).to eq(assessment.employee_survey)
      end
    end

    describe '#surveys' do
      it 'returns the employee survey' do
        expect(survey_result.surveys).to eq(assessment.staff_surveys)
      end
    end
  end

  context 'with a student survey result' do
    let(:survey_result) { SurveyResult.new(assessment, 'student') }

    describe '#survey_type' do
      it 'returns the survey type as a sym' do
        expect(survey_result.survey_type).to eq(:student)
      end
    end

    describe '#filterable_demographics' do
      it 'returns an array of filterable student survey demographics' do
        filterable_demographics = survey_result.demographics_filterable.keys

        expect(filterable_demographics).to eq(StudentSurvey.demographics_filterable.keys)
      end
    end

    describe '#all_demographics' do
      it 'returns an array of student survey demographics' do
        all_demographics = survey_result.all_demographics.keys

        expect(all_demographics).to eq(StudentSurvey.all_demographics.keys)
      end
    end

    describe '#survey' do
      it 'returns the student survey' do
        expect(survey_result.survey).to eq(assessment.student_survey)
      end
    end

    describe '#surveys' do
      it 'returns the student surveys' do
        expect(survey_result.surveys).to eq(assessment.student_surveys)
      end
    end
  end
end
