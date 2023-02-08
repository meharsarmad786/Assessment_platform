module Assessments
  module SurveyResults
    module Comparisons
      class SectionsController < BaseController
        include HasFilterableParams
        before_action :find_survey_type!

        def show
          @section = Section.find params[:id]

          render 'assessments/survey_results/sections/show'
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
