# Handles the management of likert questions, which are used in
# employee/staff assessments.
module Admins
  module Questions
    class LikertQuestionsController < Admins::BaseController
      before_action :load_section, :load_survey, :load_response_types_for_select,
        :find_previous_surveys, :store_question_mapping_params
      include Admins::HasParentQuestion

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

        # Format the data for the Question mapping fields
        if @question.mapped_to
          @mapped_to_survey_id = @question.mapped_to.survey.id
          @mapped_to_question = @question.mapped_to.number_as_text
        end
      end

      def create
        # We could validate that the user is't trying to trick the
        # `response_type` to be something other than likert/likert + na, but we
        # trust our admins for now.
        @question = @section.questions.new question_params
        if params[:question][:parent_question_id]
          parent_question = @section.questions.find params[:question][:parent_question_id]
          @question.required = false
          @question.parent_question = parent_question
        end

        # TODO: At the moment we don't alert the user if they only add one
        # of the mapping params. If the admins start doing that we should
        # show them a flash.
        if mapping_params_provided?
          unless mapping_params_valid?
            invalid_mapping_number_error!
            render :new
            return
          end
          unless assign_question_mapping!
            show_mapping_error!
            render :new
            return
          end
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
        @question.assign_attributes question_params

        # TODO: At the moment we don't alert the user if they only add one
        # of the mapping params. If the admins start doing that we should
        # show them a flash.
        if mapping_params_provided?
          unless mapping_params_valid?
            invalid_mapping_number_error!
            render :edit
            return
          end
          unless assign_question_mapping!
            show_mapping_error!
            render :edit
            return
          end
        end

        if @question.save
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

      def find_previous_surveys
        @surveys = Survey.where('created_at < ?', @survey.created_at)
          .where(
            respondent_type: @survey.respondent_type,
            organisation_type: @survey.organisation_type,
            draft: false,
          )
      end

      def assign_question_mapping!
        section_num, question_num = *params[:mapped_to_question].split('.')
        mapped_to = Question.joins(section: :survey)
          .find_by(
            "surveys.id = ? AND sections.number = ? AND questions.number = ?",
            params[:mapped_to_survey], section_num, question_num
          )

        @question.mapped_to = mapped_to
      end

      def mapping_params_provided?
        [:mapped_to_survey, :mapped_to_question].all? {|k| params[k].present?}
      end

      def mapping_params_valid?
        params[:mapped_to_question] =~ /\d+.\d+/
      end

      def show_mapping_error!
        survey_name = Survey.find(params[:mapped_to_survey]).name
        flash.now[:alert] = "Could not map this question to #{survey_name}: Question #{params[:mapped_to_question]}"
      end

      def invalid_mapping_number_error!
        flash.now[:alert] = "#{params[:mapped_to_question]} is not a valid question number"
      end

      def store_question_mapping_params
        @mapped_to_survey_id = params[:mapped_to_survey]
        @mapped_to_question = params[:mapped_to_question]
      end

      def is_integer?(string)
        string.to_i.to_s == string
      end
    end
  end
end
