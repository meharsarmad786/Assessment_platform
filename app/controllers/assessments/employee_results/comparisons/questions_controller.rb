module Assessments
  module EmployeeResults
    module Comparisons
      class QuestionsController < BaseController
        before_action :find_aggregated_answers!, :find_demographics_data!, only: [:filter_demographics]

        def show
          @question = @assessment.employee_survey.questions.find params[:id]

          unless @question.likert? || @question.likert_na?
            render status: 404, plain: 'Not found'
            return
          end

          # Copy-pasted from main questions controller
          @recommendations = @question
            .recommendations
            .order(position: :asc)
            .select(<<~SQL.squish)
              *,
              (
                SELECT 1
                FROM action_plan_items
                WHERE organisation_id = #{@organisation.id}
                AND recommendation_id = recommendations.id
              ) AS on_action_plan
            SQL
            .limit(3)

          render 'assessments/employee_results/questions/details/likert/two_assessments', layout: false
        end

        # Used for filtering the top 3/ bottom 3 demographics results - via demographics-controller.js
        # PATCH /assessments/:assessment_id/employee_results/comparisons/questions/:question_id/filter_demographics
        def filter_demographics
          @top_3_bottom_3_enabled = @demographics_data.count >= 6
          current_year = Date.today.year
          year_of_assessment = filtered_demographics_params[:assessment_year].to_i
          @assessment = @organisation.assessments.where('extract(year from created_at) = ?', year_of_assessment).first # should only be one per year

          begin
            if @comparison && @question.old_question.present?
              if year_of_assessment == current_year
                # set comparison_assessment to last years assessment
                @comparison_assessment = @organisation.assessments.where('extract(year from created_at) = ?', year_of_assessment - 1).first
                @labels = [@comparison_assessment.created_at.year, @assessment.created_at.year]
                @sets = [DemographicsData.all(@comparison_assessment, @question.old_question, @filters), DemographicsData.all(@assessment, @question, @filters)]
              elsif year_of_assessment == current_year - 1
                # set comparison_assessment to the following years assessment
                @comparison_assessment = @organisation.assessments.where('extract(year from created_at) = ?', year_of_assessment + 1).first
                @labels = [@assessment.created_at.year, @comparison_assessment.created_at.year]
                @sets = [DemographicsData.all(@assessment, @question.old_question, @filters), DemographicsData.all(@comparison_assessment, @question, @filters)]
              else
                raise
              end

              @anchor_set = @sets.find { |set| set.assessment == @assessment }

              render json: {
                'top_3_bottom_3_enabled' => @top_3_bottom_3_enabled,
                'top_3_bottom_3_html' => render_to_string(partial: 'demographics_data_comparison'),
                'all_html' => render_to_string(partial: 'assessments/shared/results/demographics/compare_all_demographics', locals: { set: @anchor_set, sets: @sets, labels: @labels })
              }
            else
              render json: 'Something went wrong.', status: :internal_server_error
            end
          rescue ActionView::Template::Error
            render json: 'Something went wrong.', status: :internal_server_error
          end
        end

        private

        def find_aggregated_answers!
          @question = Question.find(filtered_demographics_params[:question_id])
          @section = @question.section
          @aggregated_answers = AggregatedAnswer.where(assessment: @assessment, question: @section.questions)
        end

        def find_demographics_data!
          @filters = filtered_demographics_params[:filters]
          @demographics_data = DemographicsData.all(@assessment, @question, @filters)
        end

        def filtered_demographics_params
          params.permit(:question_id, :assessment_year, filters: [])
        end
      end
    end
  end
end
