# Handles answers to the Employee Assessment questions.
class EmployeeAssessments::AnswersController < ApplicationController
  before_action :authenticate_employee!

  # Although it's a create, this actually upserts, and handles an entire
  # section's worth of answers rather than just the one.
  def create
    assessment = current_employee.employee_assessments.find params[:employee_assessment_id]
    submission = assessment.submission
    section = Section.employee.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    (params[:answers] || {}).each do |question_id, answer|
      question = section.questions.find question_id
      current_answer = assessment.answers.find_or_initialize_by(
        question: question
      )

      create_value_for! question, answer, current_answer

      current_answer.comment = answer["comment"] if answer['comment'].present?

      # TODO: One day we probably need to handle these errors properly, but
      # for now we'll just silently ignore it because you have to complete
      # all the questions anyway.
      current_answer.save
    end

    if params[:submit_action] == 'save'
      flash[:notice] = 'Progress saved'
      redirect_to employee_assessment_section_path(assessment, section.number)
      return
    end

    unless submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to employee_assessment_section_path(assessment, section.number)
      return
    end

    if submission.is_completed?
      redirect_to edit_employee_assessment_path(assessment)
    else
      # Either go to the next section, or if this one's the last one, go to the
      # first incomplete one.
      # TODO: Confirm this behaviour is OK even if the user just clicked
      # 'Save progress'
      next_section = Section.employee.find_by(number: section.number + 1) || assessment.first_incomplete_section
      redirect_to employee_assessment_section_path(assessment, next_section.number) 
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
    when 'tick'
      create_tick_value_for! question, answer_params, answer
    end
  end

  def create_likert_value_for!(answer_params, answer)
    if answer_params["value"].present?
      answer.answer_value&.destroy
      answer.answer_value = LikertValue.create(chosen_option: answer_params["value"])
    end
  end

  def create_tick_value_for!(question, answer_params, answer)
    # Always delete the existing answer, because an empty submission means
    # nothing is checked, that counts as an answer. TODO we might not be 
    # happy with this fact, but solving right now is out of scope.
    answer.answer_value&.destroy
    # Convert array into hash of all possible answers. I'm not super fond
    # of this, but I'm gonna keep running with it for now, might be able to
    # make this a bit neater.
    options = question.options.each_with_object({}) do |option, acc|
      acc[option] = 0
      acc[option] += 1 if answer_params['options']&.include?(option)
    end
    answer.answer_value = TickValue.create(options: options)
  end

end
