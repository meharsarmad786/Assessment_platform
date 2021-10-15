module Assessments
  module EmployeeResults
    module Comparisons
      class SectionsController < BaseController
        def show
          @section = Section.find params[:id]

          @aggregated_answers = AggregatedAnswer.where({
            assessment_id: @assessment.id,
            question_id: @section.questions
          })
          @previous_aggregated_answers = AggregatedAnswer.where({
            assessment_id: @comparison_assessment.id,
            question_id: @section.questions.pluck(:old_question_id)
          })

          @important_questions = ImportantQuestions.new @assessment

          render 'assessments/employee_results/sections/show'
        end
      end
    end
  end
end
