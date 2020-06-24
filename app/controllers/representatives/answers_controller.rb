# Handles answers to the representative (i.e. self-assessment) questions.
class Representatives::AnswersController < ApplicationController

  # Although it's a create, this actually upserts, and handles an entire
  # section's worth of answers rather than just the one. Perhaps this controller
  # should be called `Representatives::SectionAnswersController` but that's
  # a bit long...
  def create
    self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    section = Section.representative.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    answers_params.each do |_, answer|
      current_answer = Answer.find_or_create_by(
        self_assessment_id: self_assessment.id,
        question_id: answer[:question_id]
      )
      current_answer.answer_value = answer[:answer_value]
      # TODO: One day we probably need to handle these errors properly, but
      # for now we'll just silently ignore it because you have to complete
      # all the questions anyway.
      current_answer.save
    end

    self_assessment.answers.reload

    unless self_assessment.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to self_assessment_section_path(self_assessment, section.number)
      return
    end

    if self_assessment.is_completed?
      self_assessment.update!(submitted_at: Time.now)
      flash[:notice] = 'Thank you for completing your self-assessment'
      redirect_to root_path
    else
      redirect_to self_assessment_section_path(self_assessment, section.number + 1) 
    end
  end

  def answers_params
    params.require(:answers).tap do |answers|
      answers.each do |key, answer|
        answer.permit([:question_id, :answer_value])
      end
    end
  end

end
