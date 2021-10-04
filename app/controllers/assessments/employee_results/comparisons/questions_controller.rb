module Assessments
  module EmployeeResults
    module Comparisons
      class QuestionsController < BaseController
        # TODO: Stop using @comparison and start using separate views where
        # it makes sense
        def show
          @question = @assessment.employee_survey.questions.find params[:id]
          # TODO: Don't let this render if the question isn't a likert/likert_na

          # TODO: Copy-pasted from main questions controller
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

          render 'assessments/employee_results/questions/details/likert', layout: false
        end

        private

        # Borrowed from non-comparison questions controller
        def find_question!
        end
      end
    end
  end
end
