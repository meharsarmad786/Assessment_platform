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

      if answer["value"].present?
        current_answer.answer_value&.destroy
        current_answer.answer_value = LikertValue.create(chosen_option: answer["value"])
      end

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
      # TODO: Confirm this behaviour is OK even if the user just clicked
      # 'Save progress'
      redirect_to employee_assessment_section_path(assessment, section.number + 1) 
    end
  end

end
