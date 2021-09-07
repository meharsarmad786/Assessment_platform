require 'rails_helper'

RSpec.describe 'Viewing employee results', type: :feature, js: true do
  let!(:year_old_section_title) { "Section from a year ago" }
  let!(:current_section_title) { "Section from this year" }

  let!(:organisation) { create(:organisation, :complete_with_info) }

  let!(:rep_answer_1) { create(:answer, :progress) }
  let!(:assessment_1) { rep_answer_1.submission.assessment }
  let!(:employee_answer_1) { create(:answer, :likert) }

  let!(:rep_answer_2) { create(:answer, :progress) }
  let!(:assessment_2) { rep_answer_2.submission.assessment }
  let!(:employee_answer_2) { create(:answer, :likert) }

  before do
    # Give the first assessment an old created_at date
    assessment_1.update!(created_at: 1.year.ago)
    # Associate the assessment with the org.
    assessment_1.update!(organisation: organisation)

    sign_in_and_otp organisation.owner
    complete_assessment(organisation, assessment_1, rep_answer_1, employee_answer_1)
    complete_assessment(organisation, assessment_2, rep_answer_2, employee_answer_2)

    employee_answer_1.question.section.update!(title: year_old_section_title)
    employee_answer_2.question.section.update!(title: current_section_title)

    visit "/assessments/#{assessment_2.id}/employee_results"
  end

  it "can toggle between previous results" do
    expect(page).to have_content current_section_title
    click_button assessment_2.created_at.year.to_s
    click_link assessment_1.created_at.year.to_s
    expect(current_path).to eq "/assessments/#{assessment_1.id}/employee_results"
    expect(page).to have_content year_old_section_title
    click_button assessment_1.created_at.year.to_s
    click_link assessment_2.created_at.year.to_s
    expect(current_path).to eq "/assessments/#{assessment_2.id}/employee_results"
    expect(page).to have_content current_section_title
  end
end
