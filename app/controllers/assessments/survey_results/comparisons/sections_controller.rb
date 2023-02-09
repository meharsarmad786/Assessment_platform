module Assessments
  module SurveyResults
    module Comparisons
      class SectionsController < BaseController
        include HasFilterableParams

        def show
          @section = Section.find params[:id]

          render 'assessments/survey_results/sections/show'
        end
      end
    end
  end
end
