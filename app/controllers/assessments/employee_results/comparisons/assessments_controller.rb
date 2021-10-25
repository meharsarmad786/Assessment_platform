module Assessments
  module EmployeeResults
    module Comparisons
      class AssessmentsController < BaseController
        # Show the user an assessment comparison (year on year)
        # This might not be the right controller action but I'm doing my
        # best to refactor assessments#show, sections#show, and questions#show
        # in the context of comparisons for the sake of hotwire. It might not
        # be the best approach, let's see...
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

          render 'assessments/employee_results/index'
        end
      end
    end
  end
end
