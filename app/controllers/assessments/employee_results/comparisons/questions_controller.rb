module Assessments
  module EmployeeResults
    module Comparisons
      class QuestionsController < BaseController
        def show
          @question = @assessment.employee_survey.questions.find params[:id]

          unless @question.likert? || @question.likert_na?
            render status: 404, plain: 'Not found'
            return
          end

          # Copy-pasted from main questions controller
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

          render 'assessments/employee_results/questions/details/likert/two_assessments', layout: false
        end

        private

        # Borrowed from non-comparison questions controller
        def find_question!
        end
      end
    end
  end
end
