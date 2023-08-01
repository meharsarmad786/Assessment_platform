require "rails_helper"
Rails.application.load_tasks

RSpec.describe Utilities::CopySelfAssessmentResponses, type: :service do
  context "clone_self_assessment_responses" do
    let(:user) { FactoryBot.create :user, :confirmed }
    let!(:organisation) { FactoryBot.create :organisation, owner: user }
    let!(:assessment_from) { FactoryBot.create :assessment, organisation: organisation }
    let!(:assessment_to) { FactoryBot.create :assessment, organisation: organisation }
    let!(:submission) { FactoryBot.create :submission, assessment: assessment_from, result: self_assessment }
    let!(:self_assessment) { FactoryBot.create :self_assessment }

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

    it "transitions assessment to :self_assessment_launched" do
      expect {
        subject
      }.to change { Assessment.find(assessment_to.id).current_state }.from('self_assessment_launched').to('self_assessment_closed')
    end

    it "copies the submission to the new assessment" do
      expect {
        subject
      }.to change { Assessment.find(assessment_to.id).submissions.count }.by(1)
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
