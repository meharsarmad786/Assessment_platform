# Handles answers to the representative (i.e. self-assessment) questions.
class Representatives::AnswersController < ApplicationController
  before_action :authenticate_user!

  # Although it's a create, this actually upserts, and handles an entire
  # section's worth of answers rather than just the one. Perhaps this controller
  # should be called `Representatives::SectionAnswersController` but that's
  # a bit long...
  def create
    self_assessment = current_user.self_assessments.find params[:self_assessment_id]
    submission = self_assessment.submission
    assessment = submission.assessment
    survey_ids = assessment.surveys.pluck(:id)
    sections = Section.representative.joins(:survey)
      .where(survey: { id: survey_ids, organisation_type: assessment.organisation_type })
    section = sections.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    (params[:answers] || {}).each do |question_id, answer|
      question = section.questions.find question_id
      current_answer = submission.answers.find_or_initialize_by(
        question: question
      )

      create_value_for! question, answer, current_answer

      # TODO: One day we probably need to handle these errors properly, but
      # for now we'll just silently ignore it because you have to complete
      # all the questions anyway.
      current_answer.save
    end

    if params[:submit_action] == 'save'
      flash[:notice] = 'Progress saved'
      redirect_to self_assessment_section_path(self_assessment, section.number)
      return
    end

    unless submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to self_assessment_section_path(self_assessment, section.number)
      return
    end

    if submission.is_completed?
      submission.update!(submitted_at: Time.now)

      # If all the self-assessments have been completed, close self-assessments
      # so that the organisation owner can see their results.
      assessment = submission.assessment
      if assessment.self_assessment_complete?
        assessment.transition_to! :self_assessment_closed
      end


      flash[:notice] = 'Thank you for completing your Self Assessment'
      redirect_to root_path
    else
      # Either go to the next section, or if this one's the last one, go to the
      # first incomplete one.
      # TODO: Confirm this behaviour is OK even if the user just clicked
      # 'Save progress'
      next_section = sections.find_by(number: section.number + 1) || submission.first_incomplete_section
      redirect_to self_assessment_section_path(self_assessment, next_section.number)
    end
  end

  private

  # Create the right type of AnswerValue for the question answer submitted,
  # e.g. for a likert question handle saving what the user chose, for a tick
  # question handle saving all the options they chose, etc.
  def create_value_for!(question, answer_params, answer)
    case question.response_type
    when 'progress'
      create_progress_value_for! answer_params, answer
    when 'tick'
      create_tick_value_for! question, answer_params, answer
    end
  end

  def create_progress_value_for!(answer_params, answer)
    answer.answer_value&.destroy
    answer.answer_value = ProgressValue.create(chosen_option: answer_params)
  end

  def create_tick_value_for!(question, answer_params, answer)
    # Always delete the existing answer, because an empty submission means
    # nothing is checked, that counts as an answer. TODO we might not be
    # happy with this fact, but solving right now is out of scope.
    answer.answer_value&.destroy
    answer.answer_value = TickValue.from_submitted_options(question, answer_params['options'])
  end

end
