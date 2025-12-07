# Handles answers to the Employee Assessment questions.
class StudentSurveys::AnswersController < ApplicationController
  before_action :find_student_survey_and_submission!,
    :ensure_student_survey_launched!

  # Although it's a create, this actually upserts, and handles an entire
  # section's worth of answers rather than just the one.
  def create
    sections = Section.student.where(survey: @submission.assessment.student_survey)
    section = sections.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    (params[:answers] || {}).each do |question_id, answer|
      question = section.questions.find question_id
      # Use @submission.answers instead of @student_survey.answers to ensure
      # submission_id is properly set and avoid race conditions with
      # has_many :through associations
      current_answer = @submission.answers.find_or_initialize_by(
        question: question
      )

      AnswerValueCreators::AnswerValueCreator.new(question, answer, current_answer).call

      # If we created an answer value, also save the comment, otherwise
      # remove it
      current_answer.comment = if current_answer.answer_value.present? && !current_answer.answer_value.destroyed?
        answer['comment'].presence
      end

      # If there's an answer, or a comment, save, otherwise delete if it's
      # been saved before.
      if current_answer.comment.present? || current_answer.answer_value.present?
        begin
          current_answer.save
        rescue ActiveRecord::RecordNotUnique => e
          # Handle race condition: if another request created this answer
          # between find_or_initialize_by and save, reload and try again
          current_answer = @submission.answers.find_by(question: question)
          if current_answer
            AnswerValueCreators::AnswerValueCreator.new(question, answer, current_answer).call
            current_answer.comment = if current_answer.answer_value.present? && !current_answer.answer_value.destroyed?
              answer['comment'].presence
            end
            current_answer.save
          else
            # If we still can't find it, re-raise the error
            raise e
          end
        end
      elsif current_answer.persisted?
        current_answer.destroy
      end
    end

    # Remove any leftover answers e.g. if they've un-answered an unfolding
    # question by un-exposing & re-exposing it.
    question_ids = (params[:answers] || {}).select do |_, answer|
      %w(value options comment).any? { |k| answer[k].present? }
    end
    @submission.answers
      .joins(question: :section)
      .where(sections: { id: section })
      .where.not(question_id: question_ids)
      .destroy_all

    unless @submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to student_survey_section_path(@student_survey, section.number)
      return
    end

    if @submission.is_completed?
      redirect_to edit_student_survey_path(@student_survey)
    else
      # Either go to the next section, or if this one's the last one, go to the
      # first incomplete one.
      # TODO: Confirm this behaviour is OK even if the user just clicked
      # 'Save progress'
      next_section = sections.find_by(number: section.number + 1) || @student_survey.first_incomplete_section
      redirect_to student_survey_section_path(@student_survey, next_section.number)
    end
  end

  private

  def find_student_survey_and_submission!
    @student_survey = StudentSurvey.find params[:student_survey_id]
    @submission = @student_survey.submission
    
    # Safety check: submission should always exist, but handle edge case
    unless @submission
      Rollbar.error "Submission missing for StudentSurvey #{@student_survey.id}",
        student_survey_id: @student_survey.id
      redirect_to root_path, alert: 'Sorry, there was an error loading your survey. Please try again.'
      return
    end
  end

  def ensure_student_survey_launched!
    assessment = @submission.assessment

    unless assessment.student_surveys_launched?
      redirect_to root_path, alert: 'Sorry, this assessment is currently unavailable.'
    end
  end
end
