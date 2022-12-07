require 'rails_helper'

RSpec.describe Utilities::RemoveBusinessData do
  let(:service_removes_business_data) { described_class.call }

  let!(:business_org) { FactoryBot.create :organisation }
  let!(:educational_org) { FactoryBot.create :organisation, :school }

  it 'removes business owners and keeps education owners' do
    business_owner = business_org.owner
    education_owner = educational_org.owner

    service_removes_business_data

    expect(education_owner.reload).to be_present
    expect(Organisation.find_by(id: business_owner.id)).to be_nil
  end

  it 'removes business organisations but keeps educational organisations' do
    service_removes_business_data

    expect(educational_org.reload).to be_present
    expect(Organisation.find_by(id: business_org.id)).to be_nil
  end

  context 'with representatives' do
    let!(:business_assessment) { FactoryBot.create :assessment, organisation: business_org }
    let!(:business_location) { FactoryBot.create :location, :with_representative, assessment: business_assessment }

    let!(:education_assessment) { FactoryBot.create :assessment, organisation: educational_org }
    let!(:education_location) { FactoryBot.create :location, :with_representative, assessment: education_assessment }

    it 'keeps educational representatives and locations' do
      educational_org_reps = educational_org.current_reps
      educational_locations = educational_org.locations
      educational_self_assessments = educational_org_reps.first.self_assessments

      expect { service_removes_business_data }.to_not change(educational_org_reps, :count)
      expect { service_removes_business_data }.to_not change(educational_org.users, :count)
      expect { service_removes_business_data }.to_not change(educational_locations, :count)
      expect { service_removes_business_data }.to_not change(educational_self_assessments, :count)
    end

    it 'removes business representatives' do
      business_org_reps = business_org.current_reps
      business_self_assessments = business_org_reps.first.self_assessments

      expect { service_removes_business_data }.to change(business_org_reps, :count).from(1).to(0)
      expect(business_org.users.reload).to be_empty
      expect(business_self_assessments.reload).to be_empty
    end

    it 'removes business location' do
      business_locations = business_org.locations
      expect { service_removes_business_data }.to change(business_locations, :count).from(1).to(0)
    end

    context 'with employees and employee assessment submissions' do
      let!(:business_employee) { FactoryBot.create :employee, organisation: business_org }
      let!(:education_employee) { FactoryBot.create :employee, organisation: educational_org }
      let!(:business_employee_assessment) { FactoryBot.create :employee_assessment, employee: business_employee }
      let!(:edu_employee_assessment) { FactoryBot.create :employee_assessment, employee: education_employee }

      it 'removes business organisation employees and keeps educational ones' do
        service_removes_business_data

        expect(education_employee.reload).to be_present
        expect(Employee.exists?(business_employee.id)).to eq false
      end

      it 'removes assessments from business organisation and keeps them for educational organisations' do
        # employee assessments are still considered an organisations assessment therefore the initial count is 2
        expect { service_removes_business_data }.to change(business_org.assessments, :count).from(2).to(0)
        expect { service_removes_business_data }.to_not change(educational_org.assessments, :count)
      end

      it 'removes employee assessments from business organisation and keeps them for educational organisations' do
        expect { service_removes_business_data }.to change(business_employee.employee_assessments, :count).from(1).to(0)
        expect { service_removes_business_data }.to_not change(education_employee.employee_assessments, :count)
      end
    end

    context 'with groups' do
      let!(:business_department) { create(:department, assessment: business_assessment) }
      let!(:education_department) { create(:department, assessment: education_assessment) }

      it 'removes business groups' do
        business_org_departments = business_org.departments

        expect { service_removes_business_data }.to change(business_org_departments, :count).from(1).to(0)
      end

      it 'keeps educational groups' do
        educational_org_departments = educational_org.departments

        expect { service_removes_business_data }.to_not change(educational_org_departments, :count)
      end
    end

    context 'with action line plans' do
      let!(:educational_action_plan_item) { FactoryBot.create :action_plan_item, organisation: educational_org }
      let!(:business_action_plan_item) { FactoryBot.create :action_plan_item, organisation: business_org }

      it 'removes action line plans from business organisation and keeps them for educational organisations' do
        expect { service_removes_business_data }.to change(business_org.action_plan_items, :count).from(1).to(0)
        expect { service_removes_business_data }.to_not change(educational_org.action_plan_items, :count)
      end
    end

    context 'with self assessment submissions' do
      let!(:business_self_assessment) { FactoryBot.create :self_assessment, user: business_org.owner }
      let!(:edu_self_assessment) { FactoryBot.create :self_assessment, user: educational_org.owner }
      let!(:business_submission) { FactoryBot.create :submission, :submitted, result: business_self_assessment, assessment: business_assessment }
      let!(:edu_submission) { FactoryBot.create :submission, :submitted, result: edu_self_assessment, assessment: education_assessment }

      it 'keeps educational self assessments and their submissions' do
        service_removes_business_data

        expect(edu_submission.reload).to be_present
        expect(edu_submission.assessment.reload).to be_present
        expect(edu_submission.result.reload).to be_present
        expect(edu_submission.result.user.reload).to be_present
      end

      it 'removes education self assessments and their submissions' do
        service_removes_business_data

        expect(Submission.exists?(business_submission.id)).to be false
        expect(Assessment.exists?(business_submission.assessment_id)).to be false
        expect(User.exists?(business_submission.result.user_id)).to be false
        expect(SelfAssessment.exists?(business_submission.result_id)).to be false
      end
    end
  end

  context 'with surveys, sections, questions and answers' do
    let(:business_survey_employee) { FactoryBot.create :survey, :employee, organisation_type: 'business' }
    let!(:business_section_with_answers) { FactoryBot.create :section, :with_answered_questions, survey: business_survey_employee }

    let(:edu_survey_employee) { FactoryBot.create :survey, :employee, organisation_type: 'school' }
    let!(:edu_section_with_answers) { FactoryBot.create :section, :with_answered_questions, survey: edu_survey_employee }

    it 'keeps educational surveys, sections, questions and their answers' do
      question_ids = edu_section_with_answers.questions.pluck(:id)
      answer_ids = question_ids.map do |question_id|
        Question.find(question_id).answers.pluck(:id)
      end.flatten

      question_ids.each do |question_id|
        pp Question.find(question_id).answers
        expect(Question.find(question_id)).to be_present
      end

      service_removes_business_data

      expect(Survey.exists?(edu_survey_employee.id)).to eq true
      expect(Section.exists?(edu_section_with_answers.id)).to eq true

      question_ids.each do |question_id|
        expect(Question.find(question_id)).to be_present
      end

      answer_ids.each do |answer_id|
        expect(Answer.find(answer_id)).to be_present
      end
    end

    it 'removes business surveys, sections and questions with answers' do
      question_ids = business_section_with_answers.questions.pluck(:id)
      answer_ids = question_ids.map do |question_id|
        Question.find(question_id).answers.pluck(:id)
      end.flatten

      service_removes_business_data

      expect(Survey.exists?(business_survey_employee.id)).to eq false
      expect(Section.exists?(business_section_with_answers.id)).to eq false

      question_ids.each do |question_id|
        expect(Question.exists?(question_id)).to eq false
      end

      answer_ids.each do |answer_id|
        expect(Answer.exists?(answer_id)).to eq false

      end
    end
  end
end
