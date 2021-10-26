module Assessments
  module EmployeeResults
    class ComparisonsController < ApplicationController
      before_action :authenticate_user!, :find_organisation!
      before_action :find_completed_assessments!
      before_action :load_comparison_sets
      before_action :ensure_assessment_is_paid!, :set_comparison!

      around_action :silence_logs, unless: -> { Rails.env.development? }

      def index
        # Redirect the user if their employees have not responded.
        unless @comparisons.all?(&:responded?)
          flash[:alert] = 'You cannot view the assessment results. No employees have responded yet.'
          redirect_to root_path
          return
        end

        # Fetch the sections for the most recent of the two comparisons
        @sections = @assessment.employee_survey.sections.order(number: :asc)

        # Fetch the important flags for the most recent of the two
        # TODO: This isn't taking into account any location or department
        # filters and it probably should at some point.
        @important_questions = ImportantQuestions.new @assessment

        render 'assessments/employee_results/index'
      end

      # This route is used to fetch the employee results for a section,
      # using hotwire.
      def section
        @section = Section.find(params[:section_id])

        # As above.
        @important_questions = ImportantQuestions.new @assessment

        # Pull out aggregated answers for all the questions we just render
        # 'normally'
        @aggregated_answers = @assessment.aggregated_answers

        render 'assessments/employee_results/section_frame'
      end

      private

      def find_organisation!
        @organisation = current_user.owner_of || current_user.viewable_organisation

        unless @organisation
          flash[:alert] = 'You must be signed in as the owner of an organisation in order to view assessment results'
          redirect_to root_path
        end
      end

      def load_comparison_sets
        unless params[:compare]
          # Default to current year & previous year
          assessments = @completed_assessments.last(2)
          @comparisons = ComparisonQuery.for(@organisation, [
            { assessment: assessments[0] },
            { assessment: assessments[1] }
          ])

          # For the sake of simplicity (e.g. ensure_assessment_is_paid!) we
          # treat the latter of the two assessments as the 'main' one
          @assessment = @comparisons.last.assessment
          return
        end

        @comparisons = ComparisonQuery.for(@organisation, params[:compare].map do |comparison|
          assessment = if comparison[:assessment_id]
            @organisation.assessments.completed.find comparison[:assessment_id]
          else
            # Assume most recent
            @most_recent
          end
          comparison_parameters = { assessment: assessment }
          comparison_parameters[:location] =
            assessment.locations.find(comparison[:location_id]) if comparison[:location_id]
          comparison_parameters[:department] =
            assessment.departments.find(comparison[:department_id]) if comparison[:department_id]
          comparison_parameters
        end)

        # For the sake of simplicity (e.g. ensure_assessment_is_paid!) we treat
        # the latter of the two assessments as the 'main' one
        @assessment = @comparisons.last.assessment
      end

      def set_comparison!
        @comparison = true
      end

      def find_completed_assessments!
        @completed_assessments = @organisation.assessments.completed.order(:created_at)
        @most_recent = @completed_assessments.last
      end

      def silence_logs
        logger.debug 'Supressing noisy SQL logs...'
        ActiveRecord::Base.logger.silence { yield }
      end
    end
  end
end
