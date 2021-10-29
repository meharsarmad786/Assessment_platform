module Assessments
  module EmployeeResults
    module Comparisons
      class SectionsController < BaseController
        def show
          @section = Section.find params[:id]
          @important_questions = ImportantQuestions.new @assessment
          @achievement_questions = AchievementQuestions.new @assessment

          render 'assessments/employee_results/sections/show'
        end
      end
    end
  end
end
