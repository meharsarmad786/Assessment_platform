# For rendering a section (via a turbo-frame)
module Assessments
  module EmployeeResults
    class SectionsController < BaseController
      include HasFilterableParams
      before_action :load_section, :load_aggregated_answers

      def show
        @important_questions = ImportantQuestions.new @assessment, StaffSurvey.demographics_filterable
        @achievement_questions = AchievementQuestions.new @assessment, StaffSurvey.demographics_filterable

        render layout: false
      end

      private

      # The _only_ reason the sections controller needs aggregated answers is
      # so that it can decide whether some child questions should not be
      # shown due to fewer than 6 results. This is pretty painful...
      def load_aggregated_answers
        @aggregated_answers = @assessment.aggregated_answers
          .staff
          .joins(:question)
          .where(questions: { section_id: @section })

        filter_by_location!
        filter_by_department!
      end

      def load_section
        @section = Section.find params[:id]
      end
    end
  end
end
