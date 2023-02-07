module Assessments
  module SurveyResults
    module Comparisons
      class SectionsController < BaseController
        include HasFilterableParams

        def show
          @section = Section.find params[:id]

          render 'assessments/employee_results/sections/show'
        end
      end
    end
  end
end
