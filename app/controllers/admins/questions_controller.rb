module Admins
  class QuestionsController < Admins::BaseController
    # See the specific controllers for other methods.
    def destroy
      question = Question.find params[:id]
      section = question.section
      survey = section.survey

      if question.destroy
        flash[:notice] = t(".deleted")
      else
        flash[:alert] = "Couldn't delete question. #{question.errors.full_messages.to_sentence}"
      end
      redirect_to admins_survey_path(survey, anchor: "section-#{section.id}")
    end
  end
end
