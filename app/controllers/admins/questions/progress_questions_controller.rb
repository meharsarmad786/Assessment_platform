module Admins
  module Questions
    class ProgressQuestionsController < Admins::BaseController
      before_action :load_section, :load_survey

      def new
        @question = @section.questions.new(response_type: :progress)
        @question.number = (@section.questions.maximum(:number) || 0) + 1
      end

      def edit
        @question = @section.questions.find params[:id]
      end

      def create
        @question = @section.questions.new(response_type: :progress)
        @question.attributes = question_params

        if @question.save
          flash[:notice] = "Question created"
          redirect_to admins_survey_path(@survey, anchor: "section-#{@section.id}")
        else
          render :new
        end
      end

      def update
        @question = @section.questions.find params[:id]

        if @question.update(question_params)
          flash[:notice] = "Question updated"
          redirect_to admins_survey_path(@survey, anchor: "section-#{@section.id}")
        else
          render :edit
        end
      end

      def destroy
        @question = @section.questions.find params[:id]

        if @question.destroy
          flash[:notice] = "Question deleted"
        else
          flash[:alert] = "Couldn't delete question. #{@question.errors.full_messages.to_sentence}"
        end
        redirect_to admins_survey_path(@survey, anchor: "section-#{@section.id}")
      end

      private

      def load_section
        @section = Section.find params[:section_id]
      end

      def load_survey
        @survey = @section.survey
      end

      def question_params
        params.require(:question).permit(:title, :number, :help, :important)
      end
    end
  end
end
