# Handles answers to the Employee Assessment questions.
class Employees::AnswersController < ApplicationController

  # Although it's a create, this actually upserts, and handles an entire
  # section's worth of answers rather than just the one.
  def create
    assessment = current_user.employee_assessments.find params[:employee_assessment_id]
    submission = assessment.submission
    section = Section.employee.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    (params[:answers] || {}).each do |question_id, answer_value|
      question = section.questions.find question_id
      current_answer = assessment.answers.find_or_initialize_by(
        question: question
      )
      puts current_answer.inspect
      current_answer.answer_value = answer_value
      current_answer.answer_value_type = 'likert'
      # TODO: One day we probably need to handle these errors properly, but
      # for now we'll just silently ignore it because you have to complete
      # all the questions anyway.
      current_answer.save
    end

    unless submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to employee_assessment_section_path(assessment, section.number)
      return
    end

    if submission.is_completed?
      assessment.update!(submitted_at: Time.now)
      flash[:notice] = 'Thank you for completing your assessment'
      redirect_to root_path
    else
      redirect_to employee_assessment_section_path(assessment, section.number + 1) 
    end
  end

end
