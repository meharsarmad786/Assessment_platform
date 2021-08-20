# Handles the management of likert questions, which are used in
# employee/staff assessments.
module Admins
  module Questions
    class ProgressQuestionsController < Admins::BaseController
      before_action :load_section, :load_survey

      def new
        # The user can pick between likert & likert+na, but we'll start it
        # set as likert.
        @question = @section.questions.new(response_type: :likert)
        # Pick a default question number for new questions.
        @question.number = (@section.questions.maximum(:number) || 0) + 1
      end

      def edit
        @question = @section.questions.find params[:id]
      end

      def create
        # We could validate that the user is't trying to trick the
        # `response_type` to be something other than likert/likert + na, but we
        # trust our admins for now.
        @question = @section.questions.new question_params

        if @question.save
          flash[:notice] = t(".created")
          redirect_to admins_survey_path(@survey, anchor: "section-#{@section.id}")
        else
          render :new
        end
      end

      def update
        @question = @section.questions.find params[:id]

        if @question.update(question_params)
          flash[:notice] = t(".updated")
          redirect_to admins_survey_path(@survey, anchor: "section-#{@section.id}")
        else
          render :edit
        end
      end

      private

      def load_section
        @section = Section.find params[:section_id]
      end

      def load_survey
        @survey = @section.survey
      end

      def question_params
        params
          .require(:question)
          .permit(
            :response_type, :title, :number, :help, :important, :reverse_score,
            :has_comments, :required
          )
      end
    end
  end
end
