# For rendering a section (via a turbo-frame)
module Assessments
  module SurveyResults
    class SectionsController < BaseController
      include HasFilterableParams
      before_action :find_survey_type!, :load_section, :load_aggregated_answers

      def show
        @important_questions = ImportantQuestions.new(@assessment, demographics, aggregated_answers_scope: @survey_type)
        @achievement_questions = AchievementQuestions.new @assessment, demographics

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

      # allow list
      def find_survey_type!
        @survey_type = if params[:survey_type] == 'staff'
          :staff
        elsif params[:survey_type] == 'student'
          :student
        end
      end

      def demographics
        if @survey_type == :staff
          StaffSurvey.demographics_filterable
        elsif @survey_type == :student
          StudentSurvey.demographics_filterable
        end
      end
    end
  end
end
