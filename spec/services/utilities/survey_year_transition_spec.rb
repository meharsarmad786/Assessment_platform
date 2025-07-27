require 'rails_helper'

RSpec.describe Utilities::SurveyYearTransition, type: :service do
  let!(:representative_survey) { create(:survey, :representative, name: '2024/2025 Self Assessment') }
  let!(:employee_survey) { create(:survey, :employee, name: '2024/2025 Staff Survey') }
  let!(:student_survey) { create(:survey, :student, name: '2024/2025 Student Survey') }
  
  let!(:active_representative) { create(:active_survey, survey: representative_survey, respondent_type: :representative) }
  let!(:active_employee) { create(:active_survey, survey: employee_survey, respondent_type: :employee) }
  let!(:active_student) { create(:active_survey, survey: student_survey, respondent_type: :student) }

  before do
    # Create some sections and questions for the surveys
    create(:section, survey: representative_survey, title: 'Test Section 1')
    create(:section, survey: employee_survey, title: 'Test Section 2')
    create(:section, survey: student_survey, title: 'Test Section 3')
  end

  describe '.call' do
    context 'with default target year' do
      it 'duplicates all active surveys for the next year' do
        expect {
          described_class.call
        }.to change(Survey, :count).by(3)
      end

      it 'creates surveys with correct naming convention' do
        new_surveys = described_class.call
        
        expect(new_surveys.map(&:name)).to contain_exactly(
          '2025/2026 Self Assessment',
          '2025/2026 Staff Survey', 
          '2025/2026 Student Survey'
        )
      end

      it 'sets new surveys as drafts' do
        new_surveys = described_class.call
        
        new_surveys.each do |survey|
          expect(survey.draft).to be true
        end
      end
    end

    context 'with custom target year' do
      it 'creates surveys with the specified year' do
        new_surveys = described_class.call(2026)
        
        expect(new_surveys.map(&:name)).to contain_exactly(
          '2026/2027 Self Assessment',
          '2026/2027 Staff Survey',
          '2026/2027 Student Survey'
        )
      end
    end

    context 'when no active surveys exist' do
      before do
        ActiveSurvey.destroy_all
      end

      it 'raises an error' do
        expect {
          described_class.call
        }.to raise_error('No active surveys found. Please set up active surveys first.')
      end
    end

    context 'with surveys that have different naming patterns' do
      let!(:old_survey) { create(:survey, :representative, name: 'Old Survey') }
      let!(:active_old) { create(:active_survey, survey: old_survey, respondent_type: :representative) }

      before do
        # Remove the other active surveys for this test
        ActiveSurvey.where.not(survey: old_survey).destroy_all
      end

      it 'handles surveys without year prefixes' do
        new_surveys = described_class.call
        
        expect(new_surveys.first.name).to eq('2025/2026 Old Survey')
      end
    end
  end
end 