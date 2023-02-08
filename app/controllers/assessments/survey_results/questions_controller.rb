# For rendering the details of a question (with AJAX)
module Assessments
  module SurveyResults
    class QuestionsController < BaseController
      include HasFilterableParams

      before_action :find_survey!
      before_action :load_question, :load_aggregated_answers, only: [:show]

      def show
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

        @important_questions = ImportantQuestions.new(@assessment, filterable_demographics, aggregated_answers_scope: @survey_type)
        @achievement_questions = AchievementQuestions.new @assessment, filterable_demographics

        @resources = Resource.all('Education').for_question(@question)
        set_locations_and_location!
        set_departments_and_department!
        @demographics_data = DemographicsData.all(
          @assessment,
          @question,
          all_demographics,
          location: @location,
          department: @department,
          aggregated_answers_scope: @survey_type
        )
        @top_3_bottom_3_enabled = @demographics_data.count >= Rails.configuration.minimum_granularity

        if @question.likert? || @question.likert_na?
          render 'assessments/survey_results/questions/details/likert/single_assessment', layout: false
        elsif @question.tick?
          # Construct the table data
          @table = TickboxPivotTable.new @aggregated_answers
          render 'assessments/survey_results/questions/details/tick', layout: false
        end
      end

      # Used for filtering the demographics results of a single assessment - via demographics-controller.js
      # GET /assessments/:assessment_id/survey_results/:survey_type/questions/:question_id/filter_demographics
      def filter_demographics
        @question = Question.find(params[:question_id])
        @section = @question.section
        @filters = params[:filters].present? ? params[:filters].split(',').uniq : []
        set_locations_and_location!
        set_departments_and_department!
        @demographics_data = DemographicsData.all(
          @assessment,
          @question,
          all_demographics,
          location: @location,
          department: @department,
          aggregated_answers_scope: @survey_type,
          filters: @filters
        )
        @top_3_bottom_3_enabled = @demographics_data.count >= Rails.configuration.minimum_granularity

        begin
          render partial: 'demographics_data_single', locals: {
            demographics_data: @demographics_data,
            comparison_type: 'single',
            selected_filters: @filters
          }
        rescue ActionView::Template::Error => e
          Rails.logger.error(e)
          render json: 'Something went wrong.', status: :internal_server_error
        end
      end

      private

      def find_survey!
        @survey = if @survey_type == :staff
          @assessment.employee_survey
        elsif @survey_type == :student
          @assessment.student_survey
        end
      end

      def load_question
        @question = @survey.questions.find params[:id]
      end

      def load_aggregated_answers
        @aggregated_answers = @assessment.aggregated_answers.send(@survey_type)
          .where(question: @question)

        filter_by_location!
        filter_by_department!
      end

      def filterable_demographics
        if @survey_type == :staff
          StaffSurvey.demographics_filterable
        elsif @survey_type == :student
          StudentSurvey.demographics_filterable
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
