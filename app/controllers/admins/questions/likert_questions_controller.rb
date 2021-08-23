# Handles the management of likert questions, which are used in
# employee/staff assessments.
module Admins
  module Questions
    class LikertQuestionsController < Admins::BaseController
      before_action :load_section, :load_survey,
        :load_response_types_for_select, :load_parent_question

      def new
        # The user can pick between likert & likert+na, but we'll start it
        # set as likert.
        @question = @section.questions.new(
          response_type: :likert,
          # Most likert questions have comments
          has_comments: true
        )

        if @parent_question
          @question.parent_question = @parent_question
          @question.required = false
          @question.number = (@parent_question.child_questions.maximum(:number) || 0) + 1
        else
          @question.number = (@section.questions.maximum(:number) || 0) + 1
        end
      end

      def edit
        @question = @section.questions.find params[:id]
      end

      def create
        # We could validate that the user is't trying to trick the
        # `response_type` to be something other than likert/likert + na, but we
        # trust our admins for now.
        @question = @section.questions.new question_params
        if params[:question][:parent_question_id]
          parent_question = @section.questions.find params[:question][:parent_question_id]
          @question.parent_question = parent_question
        end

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

      # Load up response types in a way that can be used with a
      # #collection_select.
      def load_response_types_for_select
        @response_types = Question.response_types
          .slice("likert", "likert_na")
          .to_a
          .map { |name, _| [I18n.t("question.response_types.#{name}"), name] }
      end

      def load_parent_question
        return unless params[:parent_question_id].present?

        @parent_question = @section.questions.find params[:parent_question_id]
      end
    end
  end
end
