require 'rails_helper'

RSpec.describe DemographicsData, type: :model do
  context 'with a complete assessment' do
    let!(:employee_answer_1) { create(:answer, :likert) }
    let!(:employee_answer_2) { create(:answer, :likert) }
    let!(:employee_answer_3) { create(:answer, :likert) }
    let!(:employee_answer_4) { create(:answer, :likert) }

    let!(:question) { employee_answer_1.question }
    let!(:assessment) { employee_answer_1.submission.assessment }
    let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

    let!(:all_answers) { [employee_answer_1, employee_answer_2, employee_answer_3, employee_answer_4] }
    let!(:happy_employee_answers) { [employee_answer_1, employee_answer_2] }
    let!(:sad_employee_answers) { [employee_answer_3, employee_answer_4] }

    before do
      Rails.configuration.minimum_granularity = 2

      assessment.employee_survey = question.section.survey
      assessment.employee_survey.update! demographics_version: 'v2'

      all_answers.each { |answer| answer.update(question: question) }

      happy_employee_answers.each do |answer|
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer.submission.result.update!({
          sex: :woman,
          gender: :matches_assignment_at_birth,
          ethnic_group: :asian_or_asian_british,
          sexuality: :lgbq,
          religion: :christian,
          parental_status: :parent,
          disability: :no,
          age: :'30_39',
          socio_economic_status: :never_lower
        })
      end

      sad_employee_answers.each do |answer|
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer.submission.result.update!({
          sex: :man,
          gender: :matches_assignment_at_birth,
          ethnic_group: :asian_or_asian_british,
          sexuality: :heterosexual,
          religion: :christian,
          parental_status: :parent,
          disability: :no,
          age: :'30_39',
          socio_economic_status: :never_lower
        })
      end

      assessment.transition_to! :setting_up
      assessment.transition_to! :self_assessment_launched
      assessment.transition_to! :self_assessment_closed
      assessment.transition_to! :employee_assessment_launched
      assessment.transition_to! :employee_assessment_closed
      ProcessAssessmentWorker.new.perform(assessment.id)
    end

    it 'can generate rows for every demographic' do
      demographics_data = DemographicsData.all(assessment, question)
      expect(demographics_data.map(&:label)).to include(
        'heterosexual', 'man', '30_39', 'asian_or_asian_british',
        'christian', 'marginalised', 'never_lower', 'no',
        'parent', 'parents_and_carers', 'lgbq', 'woman'
      )
    end

    it 'can generate rows for one filter' do
      filter = ['sex']
      demographics_data = DemographicsData.all(assessment, question, filters: filter)
      expect(demographics_data.map(&:label)).to include('man', 'woman')
      expect(demographics_data.map(&:label)).not_to include(
        'heterosexual', '30_39', 'asian_or_asian_british', 'christian',
        'marginalised', 'never_lower', 'no', 'parent',
        'parents_and_carers', 'lgbq'
      )
    end

    it 'can sanitize filters' do
      filter = [' or 1=1;', 'sex']
      demographics_data = DemographicsData.all(assessment, question, filters: filter)
      # should not error & ignore dodgy filter
      expect(demographics_data.map(&:label)).to include('man', 'woman')
    end

    after do
      Rails.configuration.minimum_granularity = original_minimum_granularity
    end
  end
end
