module Admins
  module Questions
    class TickQuestionsController < Admins::BaseController
      before_action :load_section, :load_survey
      include Admins::HasParentQuestion

      def new
        @question = @section.questions.new(response_type: :tick)

        if @parent_question
          @question.parent_question = @parent_question
          @question.number = (@parent_question.child_questions.maximum(:number) || 0) + 1
        else
          @question.number = (@section.questions.maximum(:number) || 0) + 1
        end
      end

      def edit
        @question = @section.questions.find params[:id]
      end

      def create
        @question = @section.questions.new(response_type: :tick)
        @question.attributes = question_params
        @question.options = options_from_params
        if params[:question][:parent_question_id]
          parent_question = @section.questions.find params[:question][:parent_question_id]
          @question.parent_question = parent_question
          @question.required = false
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

        # You can only edit options if the survey is in draft, otherwise you'll
        # mess with the results.
        @question.options = options_from_params if @survey.draft?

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
          .permit(:title, :number, :help, :important, :why_important, :has_comments)
      end

      # Process options from textarea: split on newline, trim any whitespace,
      # and remove any blank lines.
      def options_from_params
        params[:question][:options_as_string]
          .split("\n")
          .map(&:strip)
          .select(&:present?)
      end
    end
  end
end
