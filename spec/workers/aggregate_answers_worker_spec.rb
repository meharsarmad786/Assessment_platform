require 'rails_helper'
RSpec.describe AggregateAnswersWorker, type: :worker do
  let!(:answer) { create(:answer, :likert) }
  let!(:assessment) { answer.submission.assessment }

  before do
    answer.submission.result.update({
      sex: 0,
      gender: 0,
      sexuality: 0,
      religion: 0,
      parental_status: 0,
      disability: 0,
      belief_in_equal_opportunities: 0,
      ethnic_group: 0
    })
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

  it 'creates 256 AggregatedAnswers' do
    expect{
      subject.perform(assessment.id)
    }.to change{
      AggregatedAnswer.count
    }.from(0).to(256)
    # There are 8 columns each can hold 1 of 2 values (null or 0),
    # therefore the count should be 2^8.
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
      answer2.submission.result.update({
        sex: 1,
        gender: 1,
        sexuality: 1,
        religion: 1,
        parental_status: 1,
        disability: 1,
        belief_in_equal_opportunities: 1,
        ethnic_group: 1
      })
      answer.answer_value.update!(chosen_option: :strongly_disagree)
      answer2.answer_value.update!(chosen_option: :strongly_agree)
      answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
    end

    it 'creates 512 AggregatedAnswers' do
      expect{
        subject.perform(assessment.id)
      }.to change{
        AggregatedAnswer.count
      }.from(0).to(512)
      # The same logic applies as before, 8 columns, 1 of 2 values, so 2^8.
      # However, there are two answers with no overlap, so 2 * 2^8 -> 512.
    end

    context 'if the respondents have the same demographic data and answer value' do
      before do
        answer2.submission.result.update({
          sex: 0,
          gender: 0,
          sexuality: 0,
          religion: 0,
          parental_status: 0,
          disability: 0,
          belief_in_equal_opportunities: 0,
          ethnic_group: 0
        })
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer2.answer_value.update!(chosen_option: :strongly_disagree)
      end

      it 'should only make 256 AggregatedAnswer' do
        expect{
          subject.perform(assessment.id)
        }.to change{
          AggregatedAnswer.count
        }.from(0).to(256)
      end

      it 'each AggregatedAnswer should have a num_of_responses of 2' do
        subject.perform(assessment.id)
        agg_answer = AggregatedAnswer.find_by(assessment_id: assessment.id)
        expect(agg_answer.num_of_responses).to eq 2
      end
    end

    context 'if the respondents have the different demographic data and the same answer value' do
      before do
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer2.answer_value.update!(chosen_option: :strongly_disagree)
      end

      it 'should only make 511 AggregatedAnswer' do
        expect{
          subject.perform(assessment.id)
        }.to change{
          AggregatedAnswer.count
        }.from(0).to(511)
        # 256 for each answer totalling 512. However, the AggregateAnswer with
        # all the demographic data equal to null will be combined.
        # That record will have a `count` of 2.
      end

      it 'all but the "all-nulls" AggregatedAnswer should have a num_of_responses of 1' do
        subject.perform(assessment.id)
        agg_answer = AggregatedAnswer.find_by({
          assessment_id: assessment.id,
          sex: 0,
          gender: 0,
          sexuality: 0,
          religion: 0,
          parental_status: 0,
          disability: 0,
          belief_in_equal_opportunities: 0,
          ethnic_group: 0
        })
        expect(agg_answer.num_of_responses).to eq 1
      end

      it 'the "all-nulls" AggregatedAnswer should have a num_of_responses of 2' do
        subject.perform(assessment.id)
        agg_answer = AggregatedAnswer.find_by({
          assessment_id: assessment.id,
          sex: nil,
          gender: nil,
          sexuality: nil,
          religion: nil,
          parental_status: nil,
          disability: nil,
          belief_in_equal_opportunities: nil,
          ethnic_group: nil
        })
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
