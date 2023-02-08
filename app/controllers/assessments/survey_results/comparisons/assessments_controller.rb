module Assessments
  module SurveyResults
    module Comparisons
      class AssessmentsController < BaseController
        before_action :find_survey_type!

        # Show the user an assessment comparison (year on year)
        def show
          # Redirect the user if their employees have not responded.
          unless @comparisons.all?(&:responded?)
            flash[:alert] = 'You cannot view the survey results, there are no responses yet.'
            redirect_to root_path
            return
          end

          # Fetch the sections for the most recent of the two comparisons
          @sections = @assessment.employee_survey.sections.order(number: :asc)

          if !current_user.owner_of && !current_user.viewable_organisation
            @action_plan_items = @organisation.action_plan_items.where(created_by: current_user)
            @categories = @organisation.action_plan_summary_categories(current_user)
          else
            @action_plan_items = @organisation.action_plan_items
            @categories = @organisation.action_plan_summary_categories
          end

          render 'assessments/survey_results/index'
        end

        private

        # allow list
        def find_survey_type!
          @survey_type = if params[:survey_type] == 'staff'
            :staff
          elsif params[:survey_type] == 'student'
            :student
          end
        end
      end
    end
  end
end
