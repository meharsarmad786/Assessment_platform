# For rendering a section (via a turbo-frame)
module Assessments
  module EmployeeResults
    class SectionsController < BaseController
      before_action :load_section, :load_aggregated_answers, :filter_answers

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
    end
  end
end
