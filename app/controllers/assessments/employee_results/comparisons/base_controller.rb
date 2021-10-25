module Assessments
  module EmployeeResults
    module Comparisons
      class BaseController < ApplicationController
        before_action :authenticate_user!, :find_organisation!, :find_completed_assessments!,
          :load_comparison_sets, :ensure_assessment_is_paid!, :set_comparison!

        private

        def find_organisation!
          @organisation = current_user.owner_of || current_user.viewable_organisation

          unless @organisation
            flash[:alert] = 'You must be signed in as the owner or viewer of an organisation in order to view assessment results'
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
            @comparison_assessment = @comparisons.second_to_last.assessment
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

        def find_completed_assessments!
          @completed_assessments = @organisation.assessments
            .joins(:assessment_transitions)
            .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
            .order(:created_at)
          @most_recent = @completed_assessments.order(:created_at).last
        end

        def set_comparison!
          @comparison = true
        end
      end
    end
  end
end
