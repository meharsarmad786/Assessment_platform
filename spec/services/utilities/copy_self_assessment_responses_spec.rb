require "rails_helper"
Rails.application.load_tasks

RSpec.describe Utilities::CopySelfAssessmentResponses, type: :service do
  context "clone_self_assessment_responses" do
    let(:user) { FactoryBot.create :user, :confirmed }
    let!(:organisation) { FactoryBot.create :organisation, owner: user }
    let!(:assessment_from) { FactoryBot.create :assessment, organisation: organisation }
    let!(:assessment_to) { FactoryBot.create :assessment, organisation: organisation }
    let!(:submission) { FactoryBot.create :submission, assessment: assessment_from, result: self_assessment }
    let!(:self_assessment) { FactoryBot.create :self_assessment}
    let!(:question) { FactoryBot.create :question, :progress, section: create(:section) }
    let!(:answer) { FactoryBot.create :answer, :likert, submission: submission, question: question }

    before(:each) do
      assessment_to.transition_to! :setting_up
      assessment_to.transition_to! :self_assessment_launched
    end

    subject {
      described_class.call(assessment_from.id, assessment_to.id)
    }

    it "is successful" do
      expect{ subject }.not_to raise_error
    end


    it "transitions assessment to :self_assessment_closed" do
      expect {
        subject
      }.to change { Assessment.find(assessment_to.id).current_state }.from('self_assessment_launched').to('self_assessment_closed')
    end

    it "copies the submission to the new assessment" do
      expect {
        subject
      }.to change { Assessment.find(assessment_to.id).submissions.count }.by(1)
    end

    it "creates new submissions for the new assessment" do
      subject

      new_submission = assessment_to.reload.submissions.last

      expect(
        new_submission
      ).not_to be(submission)

      expect(
        new_submission.answers
      ).not_to include(answer)

      expect(
        new_submission.answers.count
      ).to be(submission.answers.count)
    end

    it "creates new results on the new submission" do
      subject

      new_submission = assessment_to.reload.submissions.last

      expect(
        new_submission.result
      ).not_to be(submission.result)

      expect(
        new_submission.result
      ).to be_present
    end

    it "creates new answers for the new submission" do
      subject

      new_submission = assessment_to.reload.submissions.last

      expect(
        new_submission.answers
      ).not_to include(answer)

      expect(
        new_submission.answers.count
      ).to be(submission.answers.count)
    end

    it "creates new answer values for the new submission" do
      subject

      new_submission = assessment_to.reload.submissions.last

      expect(
        new_submission.answers.map(&:answer_value)
      ).not_to include(answer.answer_value)

      expect(
        new_submission.answers.map(&:answer_value).count
      ).to be(submission.answers.map(&:answer_value).count)
    end

    context "organisations are different" do
      let!(:new_organisation) { FactoryBot.create :organisation, owner: user }
      let!(:assessment_to) { FactoryBot.create :assessment, organisation: new_organisation }

      it "is successful" do
        expect{ subject }.to raise_error "Must belong to the same organisation"
      end
    end
  end
end
