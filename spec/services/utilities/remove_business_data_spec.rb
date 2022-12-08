require 'rails_helper'

RSpec.describe Utilities::RemoveBusinessData do
  let(:service_removes_business_data) { described_class.call }

  let!(:business_org) { FactoryBot.create :organisation }
  let!(:educational_org) { FactoryBot.create :organisation, :school }
  let!(:education_assessment) { FactoryBot.create :assessment, organisation: educational_org }
  let!(:business_assessment) { FactoryBot.create :assessment, organisation: business_org }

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
    let!(:business_location) { FactoryBot.create :location, :with_representative, assessment: business_assessment }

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
    let!(:business_section) { FactoryBot.create :section, survey: business_survey_employee }

    let(:edu_survey_employee) { FactoryBot.create :survey, :employee, organisation_type: 'school' }
    let!(:edu_section) { FactoryBot.create :section, survey: edu_survey_employee }

    let!(:education_answer) { create(:answer, :likert) }
    let!(:business_answer) { create(:answer, :likert) }

    before do
      # Make sure that the answer questions are linked to the correct sections
      business_answer.question.update!(section: business_section)
      education_answer.question.update!(section: edu_section)

      # Make sure that the answer submissions are part of the right
      # assessments
      business_answer.submission.update!(assessment: business_assessment)
      education_answer.submission.update!(assessment: education_assessment)

      # Make sure the assessments are using the surveys we created
      business_assessment.update!(employee_survey: business_survey_employee)
      education_assessment.update!(employee_survey: edu_survey_employee)

      # Make sure that the employees that answered the questions are part of
      # the right organisations
      business_answer.submission.result.employee.update!(organisation: business_org)
      education_answer.submission.result.employee.update!(organisation: educational_org)
    end

    it 'Removes business stuff, keeps education stuff' do
      service_removes_business_data

      expect(Survey.exists?(id: business_survey_employee.id)).to be false
      expect(Section.exists?(id: business_section.id)).to be false

      expect(edu_survey_employee.reload).to be_present
      expect(edu_section.reload).to be_present

      expect(Assessment.exists?(id: education_assessment)).to be true
      expect(Assessment.exists?(id: business_assessment)).to be false

      expect(Question.find_by(id: business_answer.question_id)).to be_nil
      expect(Question.find_by(id: education_answer.question_id)).to be_present

      expect(Answer.find_by(id: business_answer.id)).to be_nil
      expect(Answer.find_by(id: education_answer.id)).to be_present
    end
  end
end
