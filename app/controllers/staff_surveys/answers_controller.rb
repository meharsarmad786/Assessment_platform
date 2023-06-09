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
      current_answer = @staff_survey.answers.find_or_initialize_by(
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
        # TODO: One day we probably need to handle these errors properly, but
        # for now we'll just silently ignore it because you have to complete
        # all the questions anyway.
        current_answer.save
      elsif current_answer.persisted?
        current_answer.destroy
      end
    end

    # Remove any leftover answers e.g. if they've un-answered an unfolding
    # question by un-exposing & re-exposing it.
    question_ids = (params[:answers] || {}).select do |_, answer|
      %w(value options comment).any? { |k| answer[k].present? }
    end
    @staff_survey.answers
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
  end

  def ensure_assessment_launched!
    unless @submission.assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end
end
