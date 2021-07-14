require 'rails_helper'

RSpec.describe 'SelfAssessmentOverview', type: :unit do
  let!(:answer) { create(:answer, :progress) }
  let!(:answer2) { create(:answer, :progress, question: answer.question)  }
  let(:assessment) { answer.submission.assessment }
  let(:self_assessments) { assessment.self_assessments.submitted }
  let(:self_assessment_overview) { SelfAssessmentOverview.new(self_assessments, assessment) }
  let!(:employee_answer) { create(:answer, :likert) }
  let(:section) { employee_answer.reload.question.section }

  before do
    # Join the assessment up to the survey being answered
    assessment.representative_survey = answer.question.section.survey

    answer.submission.update!(submitted_at: Time.now)
    answer2.question.update!(section_id: answer.question.section.id)
    answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
    # Pair the self assessment answers with the employee answers.
    # (Representative questions have corresponding employee assessment questions)
    employee_answer.question.update!(number: answer.question.number)
    employee_answer.question.section.update!(number: answer.question.section.number)
  end
  context "#combined_score_for" do
    context 'with multiple :yes self assessment responses' do
      before do 
        answer.answer_value.update!(chosen_option: :yes)
        answer2.answer_value.update!(chosen_option: :yes)
      end

      it 'returns :yes' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :yes
      end
    end

    context 'with multiple :no self assessment responses' do
      before do 
        answer.answer_value.update!(chosen_option: :no)
        answer2.answer_value.update!(chosen_option: :no)
      end

      it 'returns :no' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :no
      end
    end

    context 'with multiple :dont_know self assessment responses' do
      before do 
        answer.answer_value.update!(chosen_option: :dont_know)
        answer2.answer_value.update!(chosen_option: :dont_know)
      end

      it 'returns :dont_know' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :dont_know
      end
    end

    context 'with multiple :in_progress self assessment responses' do
      before do 
        answer.answer_value.update!(chosen_option: :in_progress)
        answer2.answer_value.update!(chosen_option: :in_progress)
      end

      it 'returns :in_progress' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :in_progress
      end
    end

    context 'with 1 :dont_know and 1 :yes self assessment response' do
      before do 
        answer.answer_value.update!(chosen_option: :dont_know)
        answer2.answer_value.update!(chosen_option: :yes)
      end

      it 'returns :in_progress' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :in_progress
      end
    end

    context 'with 1 :dont_know and 1 :no self assessment response' do
      before do
        answer.answer_value.update!(chosen_option: :dont_know)
        answer2.answer_value.update!(chosen_option: :no)
      end

      it 'returns :no' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :no
      end
    end

    context 'with 1 :yes and 1 :in_progress self assessment response' do
      before do 
        answer.answer_value.update!(chosen_option: :in_progress)
        answer2.answer_value.update!(chosen_option: :yes)
      end

      it 'returns :in_progress' do
        expect(self_assessment_overview.combined_score_for(section)).to equal :in_progress
      end
    end
  end
end
