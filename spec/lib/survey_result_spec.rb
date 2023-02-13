require 'rails_helper'

RSpec.describe 'SurveyResult', type: :unit do
  describe '#self.valid_types' do
    it 'returns array of valid survey result type' do
      valid_types = SurveyResult.valid_types

      expect(valid_types).to include('staff')
      expect(valid_types).to include('student')
    end
  end

  context 'with a staff survey result' do
    let(:survey_result) { SurveyResult.new('staff') }

    describe '#survey_type' do
      it 'returns the survey type as a sym' do
        expect(survey_result.survey_type).to eq(:staff)
      end
    end

    describe '#filterable_demographics' do
      it 'returns an array of filterable staff survey demographics' do
        filterable_demographics = survey_result.filterable_demographics

        expect(filterable_demographics).to eq(StaffSurvey.demographics_filterable)
      end
    end

    describe '#all_demographics' do
      it 'returns an array of staff survey demographics' do
        all_demographics = survey_result.all_demographics

        expect(all_demographics).to eq(StaffSurvey.all_demographics)
      end
    end

    describe '#supports_groups?' do
      it 'returns an array of staff survey demographics' do
        expect(survey_result.supports_groups?).to be(true)
      end
    end

    context 'with an assessment' do
      let(:assessment) { create :assessment }

      describe '#survey' do
        it "assessment's returns the employee survey" do
          expect(survey_result.survey(assessment)).to eq(assessment.employee_survey)
        end
      end
    end
  end

  context 'with a student survey result' do
    let(:survey_result) { SurveyResult.new('student') }

    describe '#survey_type' do
      it 'returns the survey type as a sym' do
        expect(survey_result.survey_type).to eq(:student)
      end
    end

    describe '#filterable_demographics' do
      it 'returns an array of filterable student survey demographics' do
        filterable_demographics = survey_result.filterable_demographics

        expect(filterable_demographics).to eq(StudentSurvey.demographics_filterable)
      end
    end

    describe '#all_demographics' do
      it 'returns an array of student survey demographics' do
        all_demographics = survey_result.all_demographics

        expect(all_demographics).to eq(StudentSurvey.all_demographics)
      end
    end

    describe '#supports_groups?' do
      it 'returns an array of staff survey demographics' do
        expect(survey_result.supports_groups?).to be(false)
      end
    end

    context 'with an assessment' do
      let(:assessment) { create :assessment, :with_student_survey }

      describe '#survey' do
        it "assessment's returns the student survey" do
          expect(survey_result.survey(assessment)).to eq(assessment.student_survey)
        end
      end
    end
  end
end
