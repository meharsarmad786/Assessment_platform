require 'rails_helper'

RSpec.describe DemographicsData, type: :model do
  context 'with a complete assessment' do
    let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

    let!(:assessment) { FactoryBot.create :assessment, :employee_assessment_launched }
    let!(:location1) { create(:location, assessment: assessment) }
    let!(:location2) { create(:location, assessment: assessment) }
    let!(:department1) { create(:department, assessment: assessment) }
    # FFaker generated me the same name on both departments and it caused test failures
    # as department2 failed validation!
    let!(:department2) { create(:department, assessment: assessment, name: 'department2') }

    let!(:employee_answer_1) { create(:answer, :likert) }
    let!(:employee_answer_2) { create(:answer, :likert) }
    let!(:employee_answer_3) { create(:answer, :likert) }
    let!(:employee_answer_4) { create(:answer, :likert) }
    let!(:question) { employee_answer_1.question }

    let!(:happy_employee_answers) { [employee_answer_1, employee_answer_2] }
    let!(:sad_employee_answers) { [employee_answer_3, employee_answer_4] }

    before do
      Rails.configuration.minimum_granularity = 2

      assessment.employee_survey = question.section.survey
      assessment.employee_survey.update! demographics_version: 'v2'

      happy_employee_answers.each do |answer|
        answer.update(question: question)
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer.submission.update!(assessment: assessment, location: location1, department: department1, submitted_at: Time.now)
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
        answer.update(question: question)
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer.submission.update!(assessment: assessment, location: location2, department: department2, submitted_at: Time.now)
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

      assessment.transition_to! :employee_assessment_closed
      ProcessAssessmentWorker.new.perform(assessment.id)
    end

    after do
      Rails.configuration.minimum_granularity = original_minimum_granularity
    end

    it 'can generate rows for every demographic' do
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, aggregated_answers_scope: :staff)
      labels = [], i18n_label = []
      demographics_data.each { |row| labels.push(row.label) && i18n_label.push(row.i18n_label) }

      expect(labels).to include(
        'heterosexual', 'man', '30_39', 'asian_or_asian_british', 'christian', 'marginalised',
        'never_lower', 'no', 'parent', 'parents_and_carers', 'lgbq', 'woman'
      )
      expect(i18n_label).to include(
        'Heterosexual', 'Men', '30 - 39', 'All racially marginalised groups', 'Asian', 'Christian',
        'Not disabled nor add. needs', 'Not low SES', 'Parents', 'Parents, guardians and carers', 'LGBQ+', 'Women'
      )
    end

    it 'can generate rows for one demographic filter' do
      filter = ['sex']
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, filters: filter, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      expect(labels).to include('Men', 'Women')
      expect(labels).not_to include(
        'Heterosexual', '30 - 39', 'All racially marginalised groups', 'Asian', 'Christian',
        'Not disabled nor add. needs', 'Not low SES', 'Parents', 'Parents, guardians and carers', 'LGBQ+'
      )
    end

    it 'can generate rows for two demographic filters' do
      filter = ['sex', 'age']
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, filters: filter, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      expect(labels).to include('Men, 30 - 39', 'Women, 30 - 39')
      expect(labels).not_to include('Men', 'Women', '30 - 39')
    end

    it 'can sanitize demographic filters' do
      filter = [' or 1=1;', 'sex']
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, filters: filter, aggregated_answers_scope: :staff)
      # should not error & should ignore dodgy filter
      expect(demographics_data.map(&:label)).to include('man', 'woman')
    end

    it 'can generate rows for one department' do
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, department: department1, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      # Department 1 demographic demographic profile
      expect(labels).to include(
        '30 - 39', 'All racially marginalised groups', 'Asian', 'Christian', 'Cisgender', 'LGBQ+',
        'Not disabled nor add. needs', 'Not low SES', 'Parents', 'Parents, guardians and carers', 'Women'
      )
      # Department 2 has heterosexual men
      expect(labels).not_to include('Heterosexual', 'Men')
    end

    it 'can generate rows for one location' do
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, location: location2, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      # Location 2 demographic demographic profile
      expect(labels).to include(
        '30 - 39', 'All racially marginalised groups', 'Asian', 'Christian', 'Cisgender',
        'Not disabled nor add. needs', 'Not low SES', 'Parents', 'Parents, guardians and carers', 'Heterosexual', 'Men'
      )
      # Location 1 has LGBQ+ women
      expect(labels).not_to include('LGBQ+', 'Women')
    end
  end

  context 'with employees from demographics with less than the minimum granularity' do
    let!(:employee_answer_1) { create(:answer, :likert) }
    let!(:employee_answer_2) { create(:answer, :likert) }
    let!(:employee_answer_3) { create(:answer, :likert) }
    let!(:employee_answer_4) { create(:answer, :likert) }
    let!(:employee_answer_5) { create(:answer, :likert) }
    let!(:question) { employee_answer_1.question }
    let!(:assessment) { employee_answer_1.submission.assessment }
    let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
    let!(:male_employee_answers) { [employee_answer_1, employee_answer_2, employee_answer_3] }
    let!(:female_employee_answers) { [employee_answer_4, employee_answer_5] }

    before do
      Rails.configuration.minimum_granularity = 3

      assessment.employee_survey = question.section.survey
      assessment.employee_survey.update! demographics_version: 'v2'

      male_employee_answers.each do |answer|
        answer.update(question: question)
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer.submission.result.update!({
          sex: :man,
          gender: :matches_assignment_at_birth,
          ethnic_group: :asian_or_asian_british,
          sexuality: :heterosexual,
          religion: :christian,
          parental_status: :none,
          disability: :no,
          age: :'30_39',
          socio_economic_status: :never_lower
        })
      end

      female_employee_answers.each_with_index do |answer, index|
        answer.update(question: question)
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer.submission.result.update!({
          sex: :woman,
          gender: :matches_assignment_at_birth,
          ethnic_group: :indigenous,
          sexuality: index, # 0 = lgbt, 1 = heterosexual
          religion: :christian,
          parental_status: :parent,
          disability: :prefer_not_to_say,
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

    after do
      Rails.configuration.minimum_granularity = original_minimum_granularity
    end

    it 'filters out demographics containing fewer people than the minimum granularity' do
      # minimum granularity is set to 3, there are 3 men and 2 women.
      filter = ['sex']
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, filters: filter, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      expect(labels).not_to include('Women')
      expect(labels).to include('Men')
    end

    it 'can create groups correctly' do
      # minimum granularity is set to 3, there are 3 Asians and 2 Indigenous employees.
      filter = ['ethnic_group']
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, filters: filter, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      expect(labels).not_to include('Indigenous')
      expect(labels).to include('Asian')
      expect(labels).to include('All racially marginalised groups')

      # Expect group to contain all 5 employees
      group = demographics_data.rows.find { |row| row.i18n_label == 'All racially marginalised groups' }
      expect(group.total).to be(5)
    end

    it 'can filter out combined demographics correctly' do
      # minimum granularity is set to 3, there are 3 Heterosexual Men, 1 LGBTQ+ Woman & 1 Heterosexual Woman.
      filter = ['sex', 'sexuality']
      demographics_data = DemographicsData.all(assessment, question, StaffSurvey.all_demographics, filters: filter, aggregated_answers_scope: :staff)
      labels = demographics_data.map(&:i18n_label)

      expect(labels).not_to include('Women, LGBQ+')
      expect(labels).not_to include('Women, Heterosexual')
      expect(labels).to include('Men, Heterosexual')

      heterosexual_men = demographics_data.rows.find { |row| row.i18n_label == 'Men, Heterosexual' }
      expect(heterosexual_men.total).to be(3)
    end
  end
end
