# For rendering the details of a question (with AJAX)
module Assessments
  module EmployeeResults
    class QuestionsController < BaseController
      before_action :load_question, :load_aggregated_answers, only: [:show]

      def show
        @recommendations = @question
          .recommendations
          .order(position: :asc)
          .select(<<~SQL.squish)
            *,
            (
              SELECT 1
              FROM action_plan_items
              WHERE organisation_id = #{@organisation.id}
              AND recommendation_id = recommendations.id
            ) AS on_action_plan
          SQL
          .limit(3)

        @important_questions = ImportantQuestions.new @assessment

        resource_type = @organisation.school? ? 'Education' : 'Business'
        @resources = Resource.all(resource_type).for_question(@question)
        @demographic_data = DemographicsData.all(@assessment, @question)
        @top_3_bottom_3_enabled = @demographic_data.count >= 6

        if @question.likert? || @question.likert_na?
          render 'assessments/employee_results/questions/details/likert/single_assessment', layout: false
        elsif @question.tick?
          # Construct the table data
          @table = TickboxPivotTable.new @aggregated_answers
          render 'assessments/employee_results/questions/details/tick', layout: false
        end
      end

      # Used for filtering the demographics results of a single assessment - via demographics-controller.js
      # PATCH /assessments/:assessment_id/employee_results/questions/:question_id/filter_demographics
      def filter_demographics
        @question = Question.find(filtered_demographics_params[:question_id])
        @section = @question.section
        @aggregated_answers = AggregatedAnswer.where(assessment: @assessment, question: @section.questions)
        @filters = filtered_demographics_params[:filters]
        @demographics_data = DemographicsData.all(@assessment, @question, @filters)
        @top_3_bottom_3_enabled = @demographics_data.count >= 6

        begin
          render json: {
            'top_3_bottom_3_enabled' => @top_3_bottom_3_enabled,
            'top_3_bottom_3_html' => render_to_string(partial: 'demographics_data_single'),
            'all_html' => render_to_string(partial: 'assessments/shared/results/all_demographics', locals: { demographics: @demographics_data })
          }
        rescue ActionView::Template::Error
          render json: 'Something went wrong.', status: :internal_server_error
        end
      end

      private

      def load_question
        @question = @assessment.employee_survey.questions.find params[:id]
      end

      def load_aggregated_answers
        @aggregated_answers = @assessment.aggregated_answers.where(question: @question)
        if current_user.non_owner_rep?
          @aggregated_answers = @aggregated_answers
            .where(location_id: current_user.representative_for)
        end

        if params[:location].present?
          @aggregated_answers = @aggregated_answers
            .where(location_id: params[:location])
        end
      end

      def filtered_demographics_params
        params.permit(:question_id, :assessment_year, filters: [])
      end
    end
  end
end
