module Assessments
  module EmployeeResults
    module Comparisons
      class AssessmentsController < BaseController
        # Show the user an assessment comparison (year on year)
        def show
          # Redirect the user if their employees have not responded.
          unless @comparisons.all?(&:responded?)
            flash[:alert] = 'You cannot view the assessment results. No employees have responded yet.'
            redirect_to root_path
            return
          end

          # Fetch the sections for the most recent of the two comparisons
          @sections = @assessment.employee_survey.sections.order(number: :asc)

          # Fetch the important flags for the most recent of the two
          # TODO: This isn't taking into account any location or department
          # filters and it probably should at some point.
          @important_questions = ImportantQuestions.new @assessment
          @achievement_questions = AchievementQuestions.new @assessment

          if !current_user.owner_of && !current_user.viewable_organisation
            @action_plan_items = @organisation.action_plan_items.where(created_by: current_user)
            @categories = @organisation.action_plan_summary_categories(current_user)
          else
            @action_plan_items = @organisation.action_plan_items
            @categories = @organisation.action_plan_summary_categories
          end

          render 'assessments/employee_results/index'
        end
      end
    end
  end
end
