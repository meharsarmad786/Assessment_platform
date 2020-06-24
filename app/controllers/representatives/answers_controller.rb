class Representatives::AnswersController < ApplicationController

  def create
    answers = answers_params[:answers]
    self_assessment = current_user.self_assessments.find answers_params[:self_assessment_id]
    section_number = answers_params[:section_number]

    if answers.nil?
      flash[:alert] = 'Please complete all the questions'
      redirect_to self_assessment_section_path(self_assessment, section_number)
      return
    end

    Answer.transaction do
      answers.each do |question_id, answer_value|
        current_answer = Answer.find_or_create_by(
          self_assessment_id: self_assessment.id,
          question_id: question_id
        )
        current_answer.answer_value = answer_value
        current_answer.save!
      end
    end

    unless self_assessment.has_completed_section(section_number, answers)
      flash[:alert] = 'Please complete all the questions'
      redirect_to self_assessment_section_path(self_assessment, section_number)
      return
    end

    if self_assessment.is_completed?
      self_assessment.update!(submitted_at: Time.now)
      flash[:notice] = 'Thank you for completing your self-assessment'
      redirect_to root_path
    else
      redirect_to self_assessment_section_path(self_assessment, section_number.to_i + 1) 
    end
  end

  def answers_params
    params.permit({ answers: {} }, :section_number, :self_assessment_id)
  end

end
