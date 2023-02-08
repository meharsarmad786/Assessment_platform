module Assessments
  module SurveyResults
    module Comparisons
      class QuestionsController < BaseController
        before_action :find_survey_type!
        before_action :find_question!, :find_demographics_data!, only: [:filter_demographics]

        def show
          # initially set this to true, after applying filters it is worked out in #filter_demographics
          @top_3_bottom_3_enabled = true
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
                LIMIT 1
              ) AS on_action_plan
            SQL
            .limit(3)

          render 'assessments/survey_results/questions/details/likert/two_assessments', layout: false
        end

        # Used for filtering the top 3/ bottom 3 demographics results - via
        # demographics-controller.js
        # PATCH /assessments/:assessment_id/survey_results/:survey_type/comparisons/questions/:question_id/filter_demographics
        def filter_demographics
          @top_3_bottom_3_enabled = @demographics_data.count >= Rails.configuration.minimum_granularity
          year_of_assessment = params[:assessment_year]

          begin
            @labels = @comparisons.map(&:label)
            @sets = @comparisons.map { |comparison| comparison.as_demographic_data_for(@question, @filters, aggregated_answers_scope: @survey_type) }
            @anchor_set = @sets.find { |set| set.assessment == @assessment }

            render partial: 'demographics_data_comparison', locals: {
              all_tab: params[:all_tab],
              active_year: year_of_assessment,
              comparison_type: 'comparison',
              selected_filters: @filters,
              labels: @labels,
              sets: @sets
            }
          rescue ActionView::Template::Error => e
            Rails.logger.error(e)
            render json: 'Something went wrong.', status: :internal_server_error
          end
        end

        private

        def find_question!
          @question = Question.find(params[:question_id])
          @section = @question.section
        end

        def find_demographics_data!
          @filters = params[:filters].present? ? params[:filters].split(',').uniq : []
          @demographics_data = DemographicsData.all(
            @assessment,
            @question,
            all_demographics,
            filters: @filters,
            aggregated_answers_scope: @survey_type
          )
        end

        # allow list
        def find_survey_type!
          @survey_type = if params[:survey_type] == 'staff'
            :staff
          elsif params[:survey_type] == 'student'
            :student
          end
        end

        def all_demographics
          if @survey_type == :staff
            StaffSurvey.all_demographics
          elsif @survey_type == :student
            StudentSurvey.all_demographics
          end
        end
      end
    end
  end
end
