# Handles the management of likert questions, which are used in
# employee/staff surveys.
module Admins
  module Questions
    class LikertQuestionsController < Admins::BaseController
      before_action :load_section, :load_survey,
        :load_response_types_for_select, :find_previous_surveys
      before_action :store_question_mapping_params, except: [:new, :edit]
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
        if @question.old_question
          @old_question_survey = @question.old_question.survey
          @old_question = @question.old_question.number_as_text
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
        else
          @question.old_question = nil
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
            :response_type, :title, :number, :help, :important, :why_important,
            :reverse_score, :has_comments, :required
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
        @surveys = Survey.where("created_at < ?", @survey.created_at)
          .where(
            respondent_type: @survey.respondent_type,
            draft: false,
          )
      end

      def assign_question_mapping!
        section_num, question_num = *params[:old_question].split(".")
        
        # Get exact match by number
        old_question = Question.joins(section: :survey)
          .find_by(
            "surveys.id = ? AND sections.number = ? AND questions.number = ?",
            params[:old_question_survey], section_num, question_num
          )
        
        # Only use title matching if no exact number match was found AND titles are 90%+ similar
        if old_question.nil? && @question.title.present?
          # Look for questions with very similar titles (90%+ similarity)
          similar_title_questions = Question.joins(section: :survey)
            .where("surveys.id = ?", params[:old_question_survey])
          
          best_match = nil
          best_similarity = 0
          
          similar_title_questions.each do |q|
            similarity = calculate_title_similarity(@question.title, q.title)
            if similarity > best_similarity && similarity >= 0.9
              best_similarity = similarity
              best_match = q
            end
          end
          
          if best_match
            old_question = best_match
          end
        end
        
        @question.old_question = old_question
      end

      def calculate_title_similarity(title1, title2)
        return 0 if title1.blank? || title2.blank?
        
        # Normalize titles for comparison
        t1 = title1.downcase.strip
        t2 = title2.downcase.strip
        
        # If titles are identical, return 1.0
        return 1.0 if t1 == t2
        
        # Calculate Levenshtein distance
        distance = levenshtein_distance(t1, t2)
        max_length = [t1.length, t2.length].max
        
        # Convert to similarity score (0.0 to 1.0)
        similarity = 1.0 - (distance.to_f / max_length)
        
        similarity
      end

      def levenshtein_distance(str1, str2)
        # Simple Levenshtein distance implementation
        matrix = Array.new(str1.length + 1) { Array.new(str2.length + 1) }
        
        (0..str1.length).each { |i| matrix[i][0] = i }
        (0..str2.length).each { |j| matrix[0][j] = j }
        
        (1..str1.length).each do |i|
          (1..str2.length).each do |j|
            if str1[i-1] == str2[j-1]
              matrix[i][j] = matrix[i-1][j-1]
            else
              matrix[i][j] = [
                matrix[i-1][j] + 1,    # deletion
                matrix[i][j-1] + 1,    # insertion
                matrix[i-1][j-1] + 1   # substitution
              ].min
            end
          end
        end
        
        matrix[str1.length][str2.length]
      end

      def mapping_params_provided?
        [:old_question_survey, :old_question].all? { |k| params[k].present? }
      end

      def mapping_params_valid?
        params[:old_question] =~ /\d+.\d+/
      end

      def show_mapping_error!
        survey_name = Survey.find(params[:old_question_survey]).name
        flash.now[:alert] = "Could not map this question to #{survey_name}: Question #{params[:old_question]}"
      end

      def invalid_mapping_number_error!
        flash.now[:alert] = "#{params[:old_question]} is not a valid question number"
      end

      def store_question_mapping_params
        if params[:old_question_survey].present?
          @old_question_survey = Survey.find(params[:old_question_survey])
        end
        @old_question = params[:old_question]
      end
    end
  end
end
