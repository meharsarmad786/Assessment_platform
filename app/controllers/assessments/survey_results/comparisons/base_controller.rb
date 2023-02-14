module Assessments
  module SurveyResults
    module Comparisons
      # Base controller for other comparison controllers. Loads the
      # @comparisons query object, makes sure the user has access to the
      # assessments they're looking at, handles any custom comparison filtering
      # etc.
      class BaseController < ApplicationController
        before_action :find_survey_type!, :find_survey_result!
        before_action :authenticate_user!, :find_organisation!, :find_completed_assessments!, :load_comparison_sets, :ensure_assessment_is_paid!, :set_comparison!

        private

        def find_organisation!
          @organisation = current_user.owner_of || current_user.viewable_organisation

          unless @organisation
            flash[:alert] = 'You must be signed in as the owner or viewer of an organisation in order to view assessment results'
            redirect_to root_path
          end
        end

        def load_comparison_sets
          if params[:compare]
            @comparisons = ComparisonQuery.for(@organisation, aggregated_answers_scope: @survey_type, comparison_options: comparison_filters)
          else
            # Default to current year & previous year
            assessments = @completed_assessments.last(2)
            @comparisons = ComparisonQuery.for(
              @organisation,
              aggregated_answers_scope: @survey_type,
              comparison_options: [
                { assessment: assessments[0] },
                { assessment: assessments[1] }
              ]
            )
          end

          # For the sake of simplicity (e.g. ensure_assessment_is_paid!) we treat
          # the latter of the two assessments as the 'main' one
          @assessment = @comparisons.last.assessment
        end

        def comparison_filters
          params[:compare].map do |comparison|
            assessment =
              if comparison[:assessment_id]
                @organisation.assessments.completed.find(comparison[:assessment_id])
              else
                # assume most recent
                @most_recent
              end
            comparison_parameters = { assessment: assessment }
            comparison_parameters[:location] = assessment.locations.find(comparison[:location_id]) if comparison[:location_id]
            comparison_parameters[:department] = assessment.departments.find(comparison[:department_id]) if comparison[:department_id]
            comparison_parameters
          end
        end

        def find_completed_assessments!
          @completed_assessments = @organisation.assessments.completed.order(:created_at)
          @most_recent = @completed_assessments.last
        end

        def set_comparison!
          @comparison = true
        end

        def find_survey_type!
          if SurveyResult.valid_types.include?(params[:survey_type])
            # to_sym to align with enums and AggAns scopes
            @survey_type = params[:survey_type].to_sym
          else
            redirect_to root_path, alert: 'Invalid survey type'
          end
        end

        def find_survey_result!
          @survey_result = SurveyResult.new(@assessment, @survey_type)
        end
      end
    end
  end
end
