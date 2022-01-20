require 'rails_helper'
RSpec.describe ProcessAssessmentWorker, type: :worker do
  let!(:answer) { create(:answer, :likert) }
  let!(:assessment) { answer.submission.assessment }
  let!(:survey) { answer.question.section.survey }

  before do
    assessment.employee_survey = survey
    # The assessment is in the employee assessment closed state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
    assessment.transition_to! :employee_assessment_closed
  end

  it 'takes an assessment id' do
    subject.perform(assessment.id)
  end

  it 'creates an AggregatedAnswer' do
    expect {
      subject.perform(assessment.id)
    }.to change {
      AggregatedAnswer.count
    }.from(0).to(1)
  end

  it 'decouples the result' do
    expect {
      subject.perform assessment.id
    }.to change {
      answer.submission.result.reload.employee_id
    }.to(nil)
  end

  it "transitions the assessment's state to employee_assessment_processed" do
    expect {
      subject.perform(assessment.id)
    }.to change {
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
      expect {
        subject.perform(assessment.id)
      }.to change {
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
        expect {
          subject.perform(assessment.id)
        }.to change {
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
        expect { subject.perform(assessment.id) }
          .to raise_exception(Statesman::TransitionFailedError)
          .and avoid_changing { AggregatedAnswer.count }
      end

      it "does not transition the assessment's state" do
        expect { subject.perform(assessment.id) }
          .to raise_exception(Statesman::TransitionFailedError)
          .and avoid_changing {
            Assessment.find(assessment.id).current_state.to_sym
          }
      end
    end
  end

  context "calculates an assessment's mark" do
    context 'if all answers are positive for one question' do
      let!(:answer2) { create(:answer, :likert, question: answer.question) }
      let!(:answer3) { create(:answer, :reverse_likert) }

      before do
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer3.question.section.update(survey: answer2.question.section.survey)
        answer2.answer_value.update!(chosen_option: :strongly_agree)
        answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
      end

      it 'the assessment has a mark of 100' do
        expect {
          subject.perform(assessment.id)
        }.to change {
          assessment.reload.mark
        }.from(nil).to(100)
      end
    end

    context 'if only 50% of the answers are positive for one question' do
      # The threshold for a positive question is 60%
      let!(:answer2) { create(:answer, :likert, question: answer.question) }
      before do
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer2.answer_value.update!(chosen_option: :strongly_disagree)
        answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
      end

      it 'the assessment has a mark of 0' do
        expect {
          subject.perform(assessment.id)
        }.to change {
          assessment.reload.mark
        }.from(nil).to(0)
      end
    end

    context 'if answers for one question are entirely positive but entirely negative for another question' do
      let!(:answer2) { create(:answer, :likert) }
      before do
        answer.answer_value.update!(chosen_option: :strongly_agree)
        answer2.question.section.update(survey: answer.question.section.survey)
        answer2.answer_value.update!(chosen_option: :strongly_disagree)
        answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
      end

      it 'the assessment has a mark of 50' do
        expect {
          subject.perform(assessment.id)
        }.to change {
          assessment.reload.mark
        }.from(nil).to(50)
      end
    end

    context 'if answers for two questions are >60% positive but entirely negative for another question' do
      # The threshold for a positive question is 60%
      let!(:answer2) { create(:answer, :likert, question: answer.question) }
      let!(:answer3) { create(:answer, :likert, question: answer.question) }
      let!(:answer4) { create(:answer, :likert) }
      let!(:answer5) { create(:answer, :likert, question: answer4.question) }
      let!(:answer6) { create(:answer, :likert, question: answer4.question) }
      let!(:answer7) { create(:answer, :likert) }

      before do
        answer.answer_value.update!(chosen_option: :strongly_agree)
        [answer2, answer3, answer4, answer5, answer6, answer7].each do |a|
          a.question.section.update(survey: answer.question.section.survey)
        end
        answer2.answer_value.update!(chosen_option: :strongly_agree)
        answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer3.answer_value.update!(chosen_option: :strongly_disagree)
        answer3.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer4.answer_value.update!(chosen_option: :strongly_agree)
        answer4.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer5.answer_value.update!(chosen_option: :strongly_agree)
        answer5.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer6.answer_value.update!(chosen_option: :strongly_disagree)
        answer6.submission.update!(assessment: assessment, submitted_at: Time.now)
        answer7.answer_value.update!(chosen_option: :strongly_disagree)
        answer7.submission.update!(assessment: assessment, submitted_at: Time.now)
      end

      it 'the assessment has a mark of 67' do
        expect {
          subject.perform(assessment.id)
        }.to change {
          assessment.reload.mark
        }.from(nil).to(67)
      end
    end

    context 'if answers for two questions are <60% positive but entirely postive for another question' do
      # The threshold for a positive question is 60%
      let!(:answer2) { create(:answer, :likert, question: answer.question) }
      let!(:answer3) { create(:answer, :likert, question: answer.question) }
      let!(:answer4) { create(:answer, :likert) }
      let!(:answer5) { create(:answer, :likert, question: answer4.question) }
      let!(:answer6) { create(:answer, :likert, question: answer4.question) }
      let!(:answer7) { create(:answer, :likert) }

      before do
        answer.answer_value.update!(chosen_option: :strongly_agree)
        [answer2, answer3, answer4, answer5, answer6, answer7].each do |ans|
          ans.question.section.update(survey: answer.question.section.survey)
          ans.submission.update!(assessment: assessment, submitted_at: Time.now)
          ans.answer_value.update!(chosen_option: :strongly_disagree)
        end
        answer7.answer_value.update!(chosen_option: :strongly_agree)
        answer7.submission.update!(assessment: assessment, submitted_at: Time.now)
      end

      it 'the assessment has a mark of 33' do
        expect {
          subject.perform(assessment.id)
        }.to change {
          assessment.reload.mark
        }.from(nil).to(33)
      end
    end

    # Handling a regression where we weren't counting likert + na answers
    # properly at all; it was just luck if some likert_values joined up to the
    # question. This test failed before the fix; there would be no mark because
    # the question would seem unanswered because there was no likert_value,
    # only a likert_na_value.
    context 'for a likert + na question' do
      let!(:answer) { create(:answer, :likert_na) }
      let!(:answer2) { create(:answer, :likert_na, question: answer.question) }

      it 'ignores na answers' do
        answer.answer_value.update!(chosen_option: :disagree)
        answer.answer_value.update!(chosen_option: :na)

        expect {
          subject.perform(assessment.id)
        }.to change {
          assessment.reload.mark
        }.from(nil).to(0)
      end
    end

    context 'for a reverse score likert question' do
      context 'if the answers are disagree' do
        before do
          answer.answer_value.update!(chosen_option: :disagree)
          answer.question.update!(reverse_score: true)
        end

        it 'the assessment has a mark of 100' do
          expect {
            subject.perform(assessment.id)
          }.to change {
            assessment.reload.mark
          }.from(nil).to(100)
        end
      end

      context 'if answers for two questions are >60% positive but entirely negative for another question' do
        # The threshold for a positive question is 60%
        let!(:answer2) { create(:answer, :likert, question: answer.question) }
        let!(:answer3) { create(:answer, :likert, question: answer.question) }
        let!(:answer4) { create(:answer, :reverse_likert) }
        let!(:answer5) { create(:answer, :likert, question: answer4.question) }
        let!(:answer6) { create(:answer, :likert, question: answer4.question) }
        let!(:answer7) { create(:answer, :reverse_likert) }

        before do
          answer.question.update!(reverse_score: true)
          answer.answer_value.update!(chosen_option: :strongly_disagree)
          [answer2, answer3, answer4, answer5, answer6, answer7].each do |a|
            a.question.section.update(survey: answer.question.section.survey)
          end
          answer2.answer_value.update!(chosen_option: :strongly_disagree)
          answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer3.answer_value.update!(chosen_option: :strongly_agree)
          answer3.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer4.answer_value.update!(chosen_option: :strongly_disagree)
          answer4.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer5.answer_value.update!(chosen_option: :strongly_disagree)
          answer5.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer6.answer_value.update!(chosen_option: :strongly_agree)
          answer6.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer7.answer_value.update!(chosen_option: :strongly_agree)
          answer7.submission.update!(assessment: assessment, submitted_at: Time.now)
        end

        it 'the assessment has a mark of 67' do
          expect {
            subject.perform(assessment.id)
          }.to change {
            assessment.reload.mark
          }.from(nil).to(67)
        end
      end

      context 'if answers for two questions are <60% positive but entirely postive for another question' do
        # The threshold for a positive question is 60%
        let!(:answer2) { create(:answer, :likert, question: answer.question) }
        let!(:answer3) { create(:answer, :likert, question: answer.question) }
        let!(:answer4) { create(:answer, :reverse_likert) }
        let!(:answer5) { create(:answer, :likert, question: answer4.question) }
        let!(:answer6) { create(:answer, :likert, question: answer4.question) }
        let!(:answer7) { create(:answer, :reverse_likert) }

        before do
          answer.question.update!(reverse_score: true)
          answer.answer_value.update!(chosen_option: :strongly_disagree)
          [answer2, answer3, answer4, answer5, answer6, answer7].each do |ans|
            ans.question.section.update(survey: answer.question.section.survey)
            ans.submission.update!(assessment: assessment, submitted_at: Time.now)
            ans.answer_value.update!(chosen_option: :strongly_agree)
          end
          answer7.answer_value.update!(chosen_option: :strongly_disagree)
          answer7.submission.update!(assessment: assessment, submitted_at: Time.now)
        end

        it 'the assessment has a mark of 33' do
          expect {
            subject.perform(assessment.id)
          }.to change {
            assessment.reload.mark
          }.from(nil).to(33)
        end
      end
    end
  end
end
