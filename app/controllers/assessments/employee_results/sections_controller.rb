# For rendering a section (via a turbo-frame)
module Assessments
  module EmployeeResults
    class SectionsController < BaseController
      before_action :load_section

      def show
        @important_questions = ImportantQuestions.new @assessment

        render layout: false
      end

      private

      def load_section
        @section = Section.find params[:id]
      end
    end
  end
end
