require 'rails_helper'

RSpec.describe StaffSurveysController do
  let(:employee) { FactoryBot.create :employee }

  context 'submitting an employee assessment' do
    let!(:section) { FactoryBot.create :section, :employee }
    let!(:staff_survey) { FactoryBot.create :staff_survey, employee: employee }
    let(:params) do
      {
        id: staff_survey.id,
        staff_survey: {
          sex: 'prefer_not_to_say',
          gender: 'prefer_not_to_say',
          ethnic_group: 'prefer_not_to_say',
          sexuality: 'prefer_not_to_say',
          religion: 'prefer_not_to_say',
          parental_status: 'none',
          disability: 'no',
          age: 'prefer_not_to_say',
          socio_economic_status: 'prefer_not_to_say',
          belief_in_equal_opportunities: 'yes'
        }
      }
    end

    context 'if the record is invalid' do
      before do
        # Join the assessment to the section.
        employee.organisation.current_assessment.employee_survey = section.survey

        sign_in employee
        allow_any_instance_of(StaffSurvey)
          .to receive(:update!)
          .and_raise(ActiveRecord::RecordInvalid)
      end

      it 'returns an error' do
        patch :update, params: params
        expect(flash[:alert]).to include('Oops! Something went wrong submitting your assessment. Please try again.')
      end
    end
  end
end
