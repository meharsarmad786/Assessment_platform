# For rendering the details of a question (with AJAX)
module Assessments
  module EmployeeResults
    class QuestionsController < BaseController
      before_action :load_question, :load_aggregated_answers, :filter_answers

      def show
        @recommendations = @question
          .recommendations
          .where('position < 4')
          .select(<<~SQL.squish)
            *,
            (
              SELECT 1
              FROM action_plan_items
              WHERE organisation_id = #{@organisation.id}
              AND recommendation_id = recommendations.id
            ) AS on_action_plan
          SQL

        @important_questions = ImportantQuestions.new @assessment

        resource_type = @organisation.school? ? 'Education' : 'Business'
        @resources = Resource.all(resource_type).for_question(@question)

        if @question.likert? || @question.likert_na?
          render 'assessments/employee_results/questions/details/likert', layout: false
        elsif @question.tick?
          # Construct the table data
          @table = TickboxPivotTable.new @aggregated_answers
          render 'assessments/employee_results/questions/details/tick', layout: false
        end
      end

      private

      def load_question
        @question = @assessment.employee_survey.questions.find params[:id]
      end

      def load_aggregated_answers
        @aggregated_answers = @assessment.aggregated_answers.where(question: @question)
      end

      # For old-school filtering
      def total
        # Sum number of responses
        @aggregated_answers.sum('num_of_responses')
      end

      def filter_answers
        # This will go away when we remove this kind of filtering.
        # Check that there are enough results to even allow filtering.
        @filtering_available = total >= Rails.configuration.minimum_granularity

        @filter_fields = AggregatedAnswer.filterable_attributes
        if @filtering_available
          filters = {}
          @filter_fields.each do |field|
            filters[field] = params[field] if params[field].present?
          end
          @aggregated_answers = @aggregated_answers.where filters

          # Check again that they've not found the needle in the haystack
          if @aggregated_answers.any? && total < Rails.configuration.minimum_granularity
            @aggregated_answers = AggregatedAnswer.none
          end
        end
      end
    end
  end
end
