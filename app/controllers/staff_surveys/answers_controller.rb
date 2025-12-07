# Handles answers to the Employee Assessment questions.
class StaffSurveys::AnswersController < ApplicationController
  before_action :authenticate_employee!, :find_staff_survey_and_submission!,
    :ensure_assessment_launched!

  # Although it's a create, this actually upserts, and handles an entire
  # section's worth of answers rather than just the one.
  def create
    sections = Section.employee.where(survey: @submission.assessment.employee_survey)
    section = sections.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    (params[:answers] || {}).each do |question_id, answer|
      question = section.questions.find question_id
      # Use @submission.answers instead of @staff_survey.answers to ensure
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

    if params[:submit_action] == 'save'
      flash[:notice] = 'Progress saved'
      redirect_to staff_survey_section_path(@staff_survey, section.number)
      return
    end

    unless @submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to staff_survey_section_path(@staff_survey, section.number)
      return
    end

    if @submission.is_completed?
      redirect_to edit_staff_survey_path(@staff_survey)
    else
      # Either go to the next section, or if this one's the last one, go to the
      # first incomplete one.
      # TODO: Confirm this behaviour is OK even if the user just clicked
      # 'Save progress'
      next_section = sections.find_by(number: section.number + 1) || @staff_survey.first_incomplete_section
      redirect_to staff_survey_section_path(@staff_survey, next_section.number)
    end
  end

  private

  def find_staff_survey_and_submission!
    @staff_survey = current_employee.staff_surveys.find params[:staff_survey_id]
    @submission = @staff_survey.submission
    
    # Safety check: submission should always exist, but handle edge case
    unless @submission
      Rollbar.error "Submission missing for StaffSurvey #{@staff_survey.id}",
        staff_survey_id: @staff_survey.id,
        employee_id: current_employee.id
      redirect_to root_path, alert: 'Sorry, there was an error loading your survey. Please try again.'
      return
    end
  end

  def ensure_assessment_launched!
    unless @submission.assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end
end
