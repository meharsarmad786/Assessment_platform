require 'rails_helper'

RSpec.describe ComparisonQuery, type: :model do
  let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
  let!(:organisation) { create(:organisation, :complete_with_info) }

  let!(:answer) { create(:answer, :likert) }
  let!(:question) { answer.question }
  let!(:assessment) { answer.submission.assessment }

  let!(:previous_answer) { create(:answer, :likert) }
  let!(:previous_question) { previous_answer.question }
  let!(:previous_assessment) { previous_answer.submission.assessment }

  before do
    Rails.configuration.minimum_granularity = 1

    previous_assessment.update(organisation: organisation, created_at: 1.year.ago)
    previous_assessment.employee_survey = previous_question.section.survey
    previous_assessment.employee_survey.update! demographics_version: 'v2'

    previous_assessment.transition_to! :setting_up
    previous_assessment.transition_to! :self_assessment_launched
    previous_answer.submission.update(submitted_at: Time.now)
    previous_answer.submission.result.update!(
      sex: :woman,
      gender: :matches_assignment_at_birth,
      ethnic_group: :asian_or_asian_british,
      sexuality: :lgbq,
      religion: :christian,
      parental_status: :parent,
      disability: :no,
      age: :'30_39',
      socio_economic_status: :never_lower
    )
    previous_assessment.transition_to! :self_assessment_closed
    previous_assessment.transition_to! :employee_assessment_launched
    previous_assessment.transition_to! :employee_assessment_closed
    ProcessAssessmentWorker.new.perform(previous_assessment.id)

    assessment.update(organisation: organisation)
    assessment.employee_survey = question.section.survey
    assessment.employee_survey.update! demographics_version: 'v2'

    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    answer.submission.result.update!(
      sex: :woman,
      gender: :matches_assignment_at_birth,
      ethnic_group: :asian_or_asian_british,
      sexuality: :lgbq,
      religion: :muslim,
      parental_status: :parent,
      disability: :no,
      age: :'30_39',
      socio_economic_status: :never_lower
    )
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
    assessment.transition_to! :employee_assessment_closed
    ProcessAssessmentWorker.new.perform(assessment.id)
  end

  after do
    Rails.configuration.minimum_granularity = original_minimum_granularity
  end

  it 'should create comparisons for an organisation' do
    filters = [
      { assessment: previous_assessment },
      { assessment: assessment }
    ]
    comparisons = ComparisonQuery.for(organisation, aggregated_answers_scope: :staff, comparison_options: filters)

    expect(comparisons.length).to eq(2)
    expect(comparisons.first.assessment.created_at.year).to eq(Time.now.year - 1)
    expect(comparisons.last.assessment.created_at.year).to eq(Time.now.year)
  end

  it 'should create comparisons ordered by assessment year' do
    filters = [
      { assessment: assessment },
      { assessment: previous_assessment }
    ]
    comparisons = ComparisonQuery.for(organisation, aggregated_answers_scope: :staff, comparison_options: filters)

    expect(comparisons.first.assessment.created_at.year).to eq(Time.now.year - 1)
    expect(comparisons.last.assessment.created_at.year).to eq(Time.now.year)
  end

  context 'a comparison' do
    let!(:filters) { [{ assessment: previous_assessment }, { assessment: assessment }] }
    let!(:comparisons) { ComparisonQuery.for(organisation, aggregated_answers_scope: :staff, comparison_options: filters) }

    it 'should have aggregated_answers' do
      expect(comparisons.last.aggregated_answers.staff.length).to eq(1)
      expect(comparisons.last.aggregated_answers.staff.first.religion).to eq(1)
    end

    it 'should have data_for_section' do
      expect(comparisons.last.data_for_section(question.section).length).to eq(1)
      expect(comparisons.last.data_for_section(question.section).first.religion).to eq(1)
    end

    it 'should have data_for_question' do
      expect(comparisons.last.data_for_question(question).length).to eq(1)
      expect(comparisons.last.data_for_question(question).first.religion).to eq(1)
    end

    it 'should have data_for_question' do
      expect(comparisons.last.label).to eq(Time.now.year.to_s)
    end

    it 'should return true for responded with staff_surveys available' do
      expect(comparisons.last.responded?).to be(true)
    end

    it 'should return as_demographic_data_for question' do
      demographics_data = comparisons.last.as_demographic_data_for(question, aggregated_answers_scope: :staff)

      expect(demographics_data.rows.map(&:i18n_label)).to include(
        '30 - 39', 'All racially marginalised groups', 'Asian', 'Cisgender',
        'LGBQ+', 'Muslim', 'Not disabled nor add. needs', 'Not low SES', 'Women',
        'Parents', 'Parents, guardians and carers', 'Religiously marginalised groups',
      )
    end
  end
end
