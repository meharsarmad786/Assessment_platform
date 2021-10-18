module Assessments
  module EmployeeResults
    module Comparisons
      class AssessmentsController < BaseController
        before_action :find_completed_assessments!

        # Show the user an assessment comparison (year on year)
        # This might not be the right controller action but I'm doing my
        # best to refactor assessments#show, sections#show, and questions#show
        # in the context of comparisons for the sake of hotwire. It might not
        # be the best approach, let's see...
        def show
          # Redirect the user if their employees have not responded.
          if @assessment.employee_assessments.none? || @comparison_assessment.employee_assessments.none?
            flash[:alert] = 'You cannot view the assessment results. No employees have responded yet.'
            redirect_to root_path
            return
          end

          @aggregated_answers = AggregatedAnswer.where assessment_id: @assessment.id
          @previous_aggregated_answers = AggregatedAnswer.where assessment_id: @comparison_assessment.id

          # Fetch the sections for the assessment
          @sections = @assessment.employee_survey.sections.order(number: :asc)

          @important_questions = ImportantQuestions.new @assessment

          render 'assessments/employee_results/index'
        end

        private

        def find_completed_assessments!
          @completed_assessments = @organisation.assessments
            .joins(:assessment_transitions)
            .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
            .order(:created_at)
          @most_recent = @completed_assessments.order(:created_at).last
        end
      end
    end
  end
end
