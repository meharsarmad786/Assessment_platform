require 'rails_helper'

RSpec.describe Assessment, type: :model do
  let(:assessment) { create :assessment }
  let(:organisation_with_student_surveys) { create :organisation, student_surveys_enabled_at: Time.current }
  let(:employee_assessment_processed) { create :assessment, :employee_assessment_processed, organisation: organisation_with_student_surveys }

  # Active Survey (student) is required for #launch_student_survey!
  let(:survey) { create :survey, :student }
  let!(:active_student_survey) { ActiveSurvey.create(survey: survey, respondent_type: :student) }

  it 'is valid' do
    expect(assessment).to be_valid
  end

  it 'knows when student surveys are enabled' do
    expect(assessment.student_surveys_enabled?).to be false
    expect(employee_assessment_processed.student_surveys_enabled?).to be true
  end

  it 'knows when staff surveys are completed' do
    expect(assessment.staff_assessment_completed?).to be false
    expect(employee_assessment_processed.staff_assessment_completed?).to be true
  end

  it 'knows when student surveys are launched' do
    expect(employee_assessment_processed.student_surveys_launched?).to be false
    employee_assessment_processed.launch_student_survey!
    expect(employee_assessment_processed.staff_assessment_completed?).to be true
  end

  it 'can launch student survey once employee assessment processed with student surveys enabled' do
    expect(employee_assessment_processed.student_surveys_launchable?).to be true
    expect(employee_assessment_processed.launch_student_survey!).to be true
  end

  it 'cannot launch student survey before employee assessment processed with student surveys enabled' do
    assessment.update(organisation: organisation_with_student_surveys)

    expect(assessment.student_surveys_launchable?).to be false
    expect(assessment.launch_student_survey!).to be false
  end

  it 'cannot launch student survey with student surveys disabled' do
    employee_assessment_processed.update(organisation: assessment.organisation)

    expect(employee_assessment_processed.student_surveys_launchable?).to be false
    expect(employee_assessment_processed.launch_student_survey!).to be false
  end
end
