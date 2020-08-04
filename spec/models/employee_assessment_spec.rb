require 'rails_helper'

RSpec.describe EmployeeAssessment, type: :model do
  let!(:organisation) { create(:organisation, :complete_with_info) }
  let!(:employee) { FactoryBot.create :employee, organisation: organisation }
  let!(:assessment) { FactoryBot.create :assessment, organisation: organisation }

  it 'a new EmployeeAssessment does not need demographic data' do
    expect{ EmployeeAssessment.create!(employee: employee) }.not_to raise_error
  end

  it 'an EmployeeAssessment requires demographic data when it is submitted ' do
    employee_assessment = EmployeeAssessment.create!(employee: employee)
    submission = Submission.create!(assessment: assessment, result: employee_assessment)
    submission.update!(submitted_at: Time.now)
    expect{ employee_assessment.update!(sex: :male) }.to raise_error
  end
end
