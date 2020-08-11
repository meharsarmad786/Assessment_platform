require 'rails_helper'
RSpec.describe AggregateAnswersWorker, type: :worker do
  let!(:answer) { create(:answer, :likert) }
  let!(:assessment) { answer.submission.assessment }

  before do
    # The assessment is in the employee assessment closed state
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
    assessment.transition_to! :employee_assessment_closed
  end

  it 'takes an assessment id' do
    subject.perform(assessment.id)
  end

  it 'creates a AggregatedAnswer' do
    expect{
      subject.perform(assessment.id)
    }.to change{
      AggregatedAnswer.count
    }.from(0).to(1)
  end

  it "transitions the assessment's state to employee_assessment_processed" do
    expect{
      subject.perform(assessment.id)
    }.to change{
      Assessment.find(assessment.id).current_state.to_sym
    }.from(:employee_assessment_closed).to(:employee_assessment_processed)
  end

  context 'with multiple answers' do
    let!(:answer2) { create(:answer, :likert, question: answer.question) }
    before do
      answer.answer_value.update!(chosen_option: :strongly_disagree)
      answer2.answer_value.update!(chosen_option: :strongly_agree)
      answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
    end

    it 'creates multiple AggregatedAnswers' do
      expect{
        subject.perform(assessment.id)
      }.to change{
        AggregatedAnswer.count
      }.from(0).to(2)
    end

    context 'if the respondents have the same demographic data and answer value' do
      before do
        answer.submission.result.update(gender: :woman, religion: :muslim)
        answer2.submission.result.update(gender: :woman, religion: :muslim)
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer2.answer_value.update!(chosen_option: :strongly_disagree)
      end

      it 'should only make one AggregatedAnswer' do
        expect{
          subject.perform(assessment.id)
        }.to change{
          AggregatedAnswer.count
        }.from(0).to(1)
      end

      it 'the AggregatedAnswer should have a num_of_responses of 2' do
        subject.perform(assessment.id)
        agg_answer = AggregatedAnswer.find_by(assessment_id: assessment.id)
        expect(agg_answer.num_of_responses).to eq 2
      end
    end

    context 'if the worker errors' do
      RSpec::Matchers.define_negated_matcher :avoid_changing, :change

      before do
        # Transition the assessment out of a usable state
        assessment.transition_to! :employee_assessment_processed
      end

      it 'does not create any AggregatedAnswers' do
        expect{ subject.perform(assessment.id) }
          .to raise_exception(Statesman::TransitionFailedError)
          .and avoid_changing{ AggregatedAnswer.count }
      end

      it "does not transition the assessment's state" do
        expect{ subject.perform(assessment.id)}
          .to raise_exception(Statesman::TransitionFailedError)
          .and avoid_changing{
            Assessment.find(assessment.id).current_state.to_sym
          }
      end
    end
  end
end
