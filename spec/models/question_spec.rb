require 'rails_helper'

RSpec.describe Question, type: :model do
  let(:required_question) { create :question, :likert }
  let(:optional_question) { create :question, :likert, :optional }
  let!(:likert_na_question) { create :question, :likert_na }
  let!(:likert_question) { create :question, :likert }
  let!(:progress_question) { create :question, :progress }
  let!(:tick_question) { create :question, :tick }
  let!(:student_question) { create :question, :student_likert }

  it 'is valid' do
    expect(build(:question, :likert)).to be_valid
    expect(build(:question, :progress)).to be_valid
  end

  it 'returns the correct survey type' do
    expect(tick_question.survey_type).to eq('staff')
    expect(student_question.survey_type).to eq('student')
  end

  it 'can be copied to a different section' do
    survey = Survey.new(name: 'Test survey', respondent_type: 'employee', demographics_version: 'v2')
    section = Section.new(survey: survey, title: 'Test section', lead: 'My section', number: 1)

    question = create(:question, :likert, :with_child_question, :with_recommendations)
    duplicate = question.deep_copy_to!(section)

    expect(duplicate.title).to eq(question.title)
    expect(duplicate.section).to eq(section)
    expect(duplicate.child_questions.first.section).to eq(section)
    expect(duplicate.child_questions.pluck(:title)).to match_array(question.child_questions.pluck(:title))
    expect(duplicate.recommendations.pluck(:title)).to match_array(question.recommendations.pluck(:title))

    expect(duplicate.section).to_not eq(question.section)
    expect(duplicate.child_questions.pluck(:id)).not_to match_array(question.child_questions.pluck(:id))
    expect(duplicate.recommendations.pluck(:id)).not_to match_array(question.recommendations.pluck(:id))
  end

  context 'old_question mappings' do
    context 'likert -> likert' do
      it 'is valid' do
        required_question.old_question = likert_question
        expect(required_question).to be_valid
      end
    end

    context 'likert -> likert_na' do
      it 'is not valid' do
        required_question.old_question = likert_na_question
        expect(required_question).to be_valid
      end
    end

    context 'likert -> not likert' do
      it 'is not valid' do
        required_question.old_question = progress_question
        expect(required_question).to_not be_valid
      end
    end

    context 'cannot map two question in a survey to the same old question' do
      let!(:old_question) { create :question, :likert }
      let!(:associated_question) { create :question, :likert, old_question: old_question }
      let!(:new_question) { create :question, :likert }

      before do
        new_question.section.update!(survey_id: associated_question.section.survey_id)
      end

      it 'is not valid' do
        new_question.old_question = old_question
        expect(new_question).to_not be_valid
      end
    end
  end

  describe '.required' do
    # calling the scope
    subject { described_class.required }

    before do
      required_question
      optional_question
    end

    it 'should contain required questions' do
      expect(subject).to include(required_question)
    end

    it 'should not contain optional questions' do
      expect(subject).to_not include(optional_question)
    end
  end

  describe '.not_required' do
    subject { described_class.not_required }

    before do
      required_question
      optional_question
    end

    it 'should not contain required questions' do
      expect(subject).to_not include(required_question)
    end

    it 'should contain optional questions' do
      expect(subject).to include(optional_question)
    end
  end

  describe 'important' do
    it 'can be important if not tick' do
      likert_na_question.update(important: true)
      likert_question.update(important: true)
      progress_question.update(important: true)

      expect(likert_na_question).to be_valid
      expect(likert_question).to be_valid
      expect(progress_question).to be_valid
    end

    it 'should not be important if tick' do
      tick_question.update(important: true)
      expect(tick_question).to_not be_valid
      expect(tick_question.errors.full_messages.first).to eq('Tick can not be important')
    end
  end

  describe 'with_minimum_response_counts_for(assessment)' do
    context 'with minimum granularity set to something other than 0' do
      let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
      around do |example|
        Rails.configuration.minimum_granularity = 1
        example.run
        Rails.configuration.minimum_granularity = original_minimum_granularity
      end

      before do
        # Answer twice for one question
        2.times { create :answer, :likert }
        Answer.update_all question_id: Question.first.id

        # Answer once for another
        answer = create :answer, :likert

        # Make sure they're all part of the same assessment, and that
        # the submissions are submitted
        Submission.update_all(
          assessment_id: Assessment.first.id,
          submitted_at: Time.now
        )

        @assessment = Assessment.first
        # Make sure the questions are all part of the staff survey
        Section.update_all(survey_id: @assessment.employee_survey.id)

        @visible_question = Question.first
        @hidden_question = answer.question
      end

      context 'with a completed assessment' do
        before do
          # *cough*
          @assessment.transition_to! :setting_up
          @assessment.transition_to! :self_assessment_launched
          @assessment.transition_to! :self_assessment_closed
          @assessment.transition_to! :employee_assessment_launched
          @assessment.transition_to! :employee_assessment_closed
          # Close the assessment
          ProcessAssessmentWorker.new.perform(@assessment.id)
        end

        it 'returns the right questions' do
          aggregated_answers = AggregatedAnswer.where(assessment: @assessment)
          result = Question.with_minimum_response_counts_for(aggregated_answers)
          expect(result).to include(@visible_question)
          expect(result).to_not include(@hidden_question)
        end
      end
    end
  end
end
