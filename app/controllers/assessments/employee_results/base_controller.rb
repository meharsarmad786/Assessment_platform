module Assessments
  module EmployeeResults
    class BaseController < ApplicationController
      before_action :authenticate_user!, :find_organisation!, :load_assessment!,
        :ensure_assessment_is_paid!

      private

      # You can view section bars for an assessment if:
      # - you're the owner
      # - you're a viewer
      def load_assessment!
        # Compose together...
        assessments = Assessment.none

        # Owned assessments
        if current_user.owner_of.present?
          assessments = Assessment.where(organisation: current_user.owner_of)
        end

        # And viewable ones
        if current_user.viewable_organisation.present?
          assessments = assessments.or(
            Assessment.where(organisation: current_user.viewable_organisation)
          )
        end

        # Now check the ID
        @assessment = assessments.find params[:assessment_id]
      end

      def find_organisation!
        @organisation = current_user.owner_of || current_user.viewable_organisation

        unless @organisation
          flash[:alert] = 'You must be signed in as the owner or viewer of an organisation '\
                          'in order to view assessment results'
          redirect_to root_path
        end
      end

      # For old-school filtering
      def total
        # Sum number of responses
        @aggregated_answers.sum('num_of_responses')
      end
    end
  end
end
