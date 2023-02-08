require 'rails_helper'
RSpec.describe ProcessStudentSurveyWorker, type: :worker do
  let!(:answer) { create(:answer, :student_likert) }
  let!(:assessment) { answer.submission.assessment }
  let!(:survey) { answer.question.section.survey }

  before do
    # ensure student surveys are enabled
    assessment.organisation.update(student_surveys_enabled_at: Time.current)
    # ensure the assessment has the student survey attached
    assessment.update!(student_survey: survey)
    # ensure the assessment is in the correct state to launch student surveys
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
    assessment.transition_to! :employee_assessment_closed
    assessment.transition_to! :employee_assessment_processed
    # ensure student surveys are launched
    assessment.update(student_survey_launched_at: Time.current)
  end

  context 'when passed an assessment id with the assessment in the correct state' do
    it 'can perform correctly' do
      expect { subject.perform(assessment.id) }
        # creates student Aggregated Answers
        .to change { AggregatedAnswer.student.count }.from(0).to(1)
        # decouples the result from the student
        .and change { answer.submission.result.reload.student_id }.to(nil)
        # closes the student survey
        .and change { Assessment.find(assessment.id).student_survey_processed_at }.from(nil)
    end

    context 'with multiple answers' do
      let!(:answer2) { create(:answer, :student_likert, question: answer.question) }

      before do
        answer.answer_value.update!(chosen_option: :strongly_disagree)
        answer2.answer_value.update!(chosen_option: :strongly_agree)
        answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
      end

      it 'creates multiple AggregatedAnswers' do
        expect { subject.perform(assessment.id) }
          .to change { AggregatedAnswer.student.count }
          .from(0).to(2)
      end

      context 'if the respondents have the same demographic data and answer value' do
        before do
          answer.submission.result.update(sex: :girl, religion: :muslim)
          answer2.submission.result.update(sex: :girl, religion: :muslim)
          answer.answer_value.update!(chosen_option: :strongly_disagree)
          answer2.answer_value.update!(chosen_option: :strongly_disagree)
        end

        it 'should only make one AggregatedAnswer with 2 ' do
          expect { subject.perform(assessment.id) }
            .to change { AggregatedAnswer.count }
            .from(0).to(1)

          agg_answer = AggregatedAnswer.find_by(assessment_id: assessment.id)
          expect(agg_answer.num_of_responses).to eq(2)
        end
      end

      context 'if the worker errors' do
        RSpec::Matchers.define_negated_matcher :avoid_changing, :change

        context 'with student surveys disabled on the organisation' do
          before do
            assessment.organisation.update(student_surveys_enabled_at: nil)
          end

          it 'raises an error and does not perform' do
            expect { subject.perform(assessment.id) }
              .to raise_exception(RuntimeError, 'Student surveys not enabled')
              .and avoid_changing { AggregatedAnswer.student.count }
              .and avoid_changing { assessment.reload.student_survey_processed_at }
          end
        end

        context 'with student surveys not launched' do
          before do
            assessment.update(student_survey_launched_at: nil)
          end

          it 'raises an error and does not perform' do
            expect { subject.perform(assessment.id) }
              .to raise_exception(RuntimeError, 'Student surveys not launched')
              .and avoid_changing { AggregatedAnswer.student.count }
              .and avoid_changing { assessment.reload.student_survey_processed_at }
          end
        end

        context 'with student surveys already processed' do
          before do
            assessment.update(student_survey_processed_at: Time.current)
          end

          it 'raises an error and does not perform' do
            expect { subject.perform(assessment.id) }
              .to raise_exception(RuntimeError, 'Student surveys already processed')
              .and avoid_changing { AggregatedAnswer.student.count }
              .and avoid_changing { assessment.reload.student_survey_processed_at }
          end
        end
      end
    end
  end
end
