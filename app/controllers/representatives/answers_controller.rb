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
    section = Section.representative.find_by(number: params[:section_number])

    # Note; this isn't in a transaction because we actually want to save
    # answers even if they don't all save e.g. if they miss one.
    (params[:answers] || {}).each do |question_id, answer_value|
      question = section.questions.find question_id
      current_answer = submission.answers.find_or_initialize_by(
        question: question
      )

      current_answer.answer_value&.destroy
      current_answer.answer_value = ProgressValue.create(chosen_option: answer_value)

      # TODO: One day we probably need to handle these errors properly, but
      # for now we'll just silently ignore it because you have to complete
      # all the questions anyway.
      current_answer.save
    end

    unless submission.has_completed(section)
      flash[:alert] = 'Please complete all the questions'
      redirect_to self_assessment_section_path(self_assessment, section.number)
      return
    end

    if submission.is_completed?
      submission.update!(submitted_at: Time.now)

      # At this point, if the user is the organisation owner, and they chose to
      # only complete one self-assessment for the whole organisation, we close
      # the self-assessments so that they can see their results. If they have
      # reps, they'll need to close self-assessments manually via the dashboard.
      assessment = submission.assessment
      if assessment.organisation.representatives.none?
        assessment.transition_to! :self_assessment_closed
      end

      flash[:notice] = 'Thank you for completing your self-assessment'
      redirect_to root_path
    else
      redirect_to self_assessment_section_path(self_assessment, section.number + 1) 
    end
  end

end
