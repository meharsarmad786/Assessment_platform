require 'rails_helper'

RSpec.describe EmployeeAssessmentsController do
  let(:employee) { FactoryBot.create :employee }

  it "returns an error if there are no employee survey sections" do
    sign_in_employee employee
    get :new
    expect(flash[:alert]).to include("you cannot complete an assessment at this time")
  end

  context "submitting an employee assessment" do
    let!(:section) { FactoryBot.create :section, :employee_survey }
    let!(:employee_assessment) { FactoryBot.create :employee_assessment, employee: employee }
    let(:params) { {
      id: employee_assessment.id,
      employee_assessment: {
        sex: 'prefer_not_to_say',
        gender: 'prefer_not_to_say',
        ethnic_group: 'prefer_not_to_say',
        sexuality: 'prefer_not_to_say',
        religion: 'prefer_not_to_say',
        parental_status: 'none',
        disability: 'no',
        belief_in_equal_opportunities: 'yes'
      }
    } }

    context "if the record is invalid" do
      before do
        sign_in_employee employee
        allow_any_instance_of(EmployeeAssessment).
          to receive(:update!).
          and_raise(ActiveRecord::RecordInvalid)
      end

      it 'returns an error' do
        patch :update, params: params
        expect(flash[:alert]).to include("Oops! Something went wrong submitting your assessment. Please try again.")
      end
    end

    it 'decouples the employee from their assessment' do
      sign_in_employee employee
      expect {
        patch :update, params: params
      }.to change { employee_assessment.reload.employee }.from(employee).to(nil)
    end

  end
end
