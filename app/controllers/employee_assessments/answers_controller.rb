# Handles answers to the Employee Assessment questions.
class EmployeeAssessments::AnswersController < ApplicationController
  before_action :authenticate_employee!, :find_employee_assessment_and_submission!,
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
      current_answer = @employee_assessment.answers.find_or_initialize_by(
        question: question
      )

      create_value_for! question, answer, current_answer

      # If we created an answer value, also save the comment, otherwise 
      # remove it
      if current_answer.answer_value.present? && !current_answer.answer_value.destroyed?
        current_answer.comment = answer["comment"].presence
      else
        current_answer.comment = nil
      end

      # If there's an answer, or a comment, save, otherwise delete if it's
      # been saved before.
      if current_answer.comment.present? || current_answer.answer_value.present?
        # TODO: One day we probably need to handle these errors properly, but
        # for now we'll just silently ignore it because you have to complete
        # all the questions anyway.
        current_answer.save
      else
        current_answer.destroy if current_answer.persisted?
      end
    end

    # Remove any leftover answers e.g. if they've un-answered an unfolding
    # question by un-exposing & re-exposing it.
    question_ids = params[:answers].select do |_, answer|
      %w(value options comment).any? { |k| answer[k].present? }
    end
    @employee_assessment.answers.
      joins(question: :section).
      where(sections: {id: section}).
      where.not(question_id: question_ids).
      destroy_all

    if params[:submit_action] == 'save'
      flash[:notice] = 'Progress saved'
      redirect_to employee_assessment_section_path(@employee_assessment, section.number)
      return
    end

    unless @submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to employee_assessment_section_path(@employee_assessment, section.number)
      return
    end

    if @submission.is_completed?
      redirect_to edit_employee_assessment_path(@employee_assessment)
    else
      # Either go to the next section, or if this one's the last one, go to the
      # first incomplete one.
      # TODO: Confirm this behaviour is OK even if the user just clicked
      # 'Save progress'
      next_section = sections.find_by(number: section.number + 1) || @employee_assessment.first_incomplete_section
      redirect_to employee_assessment_section_path(@employee_assessment, next_section.number)
    end
  end

  private

  # Create the right type of AnswerValue for the question answer submitted,
  # e.g. for a likert question handle saving what the user chose, for a tick
  # question handle saving all the options they chose, etc.
  def create_value_for!(question, answer_params, answer)
    case question.response_type
    when 'likert'
      create_likert_value_for! answer_params, answer
    when 'likert_na'
      create_likert_na_value_for! answer_params, answer
    when 'tick'
      create_tick_value_for! question, answer_params, answer
    end
  end

  def create_likert_value_for!(answer_params, answer)
    answer.answer_value&.destroy
    if answer_params["value"].present?
      answer.answer_value = LikertValue.create(chosen_option: answer_params["value"])
    end
  end

  def create_likert_na_value_for!(answer_params, answer)
    answer.answer_value&.destroy
    if answer_params["value"].present?
      answer.answer_value = LikertNaValue.create(chosen_option: answer_params["value"])
    end
  end

  def create_tick_value_for!(question, answer_params, answer)
    # Always delete the existing answer, because an empty submission means
    # nothing is checked, that counts as an answer. TODO we might not be
    # happy with this fact, but solving right now is out of scope.
    answer.answer_value&.destroy
    answer_value = TickValue.from_submitted_options(question, answer_params['options'])
    answer.answer_value = answer_value
  end

  def find_employee_assessment_and_submission!
    @employee_assessment = current_employee.employee_assessments.find params[:employee_assessment_id]
    @submission = @employee_assessment.submission
  end

  def ensure_assessment_launched!
    unless @submission.assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end
end
