# For rendering a section (via a turbo-frame)
module Assessments
  module EmployeeResults
    class SectionsController < BaseController
      before_action :load_section, :load_aggregated_answers

      def show
        @important_questions = ImportantQuestions.new @assessment

        render layout: false
      end

      private

      def load_aggregated_answers
        @aggregated_answers = @assessment.aggregated_answers
      end

      def load_section
        @section = Section.find params[:id]
      end

      # For old-school filtering
      def total
        # Sum number of responses
        @aggregated_answers.sum('num_of_responses')
      end
    end
  end
end
