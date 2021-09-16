require "rails_helper"

RSpec.describe Question, type: :model do
  let(:required_question) { create :question, :likert }
  let(:optional_question) { create :question, :likert, :optional }

  it "is valid" do
    expect(build(:question, :likert)).to be_valid
    expect(build(:question, :progress)).to be_valid
  end

  context "old_question mappings" do
    context "likert -> likert" do
      let!(:likert_question) { create :question, :likert }
      it "is valid" do
        required_question.old_question = likert_question
        expect(required_question).to be_valid
      end
    end

    context "likert -> likert_na" do
      let!(:likert_na_question) { create :question, :likert_na }
      it "is not valid" do
        required_question.old_question = likert_na_question
        expect(required_question).to be_valid
      end
    end

    context "likert -> not likert" do
      let!(:progress_question) { create :question, :progress }
      it "is not valid" do
        required_question.old_question = progress_question
        expect(required_question).to_not be_valid
      end
    end

    context "cannot map two question in a survey to the same old question" do
      let!(:old_question) { create :question, :likert }
      let!(:associated_question) { create :question, :likert, old_question: old_question }
      let!(:new_question) { create :question, :likert }

      before do
        new_question.section.update!(survey_id: associated_question.section.survey_id)
      end

      it "is not valid" do
        new_question.old_question = old_question
        expect(new_question).to_not be_valid
      end
    end
  end

  describe ".required" do
    # calling the scope
    subject { described_class.required }

    before do
      required_question
      optional_question
    end

    it "should contain required questions" do
      expect(subject).to include(required_question)
    end

    it "should not contain optional questions" do
      expect(subject).to_not include(optional_question)
    end
  end

  describe ".not_required" do
    subject { described_class.not_required }

    before do
      required_question
      optional_question
    end

    it "should not contain required questions" do
      expect(subject).to_not include(required_question)
    end

    it "should contain optional questions" do
      expect(subject).to include(optional_question)
    end
  end
end
