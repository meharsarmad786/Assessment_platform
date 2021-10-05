module Assessments
  module EmployeeResults
    module Questions
      # Needs the same data as QuestionsController but just displays bars
      class BarsController < QuestionsController
        def show
          render layout: false
        end
      end
    end
  end
end
