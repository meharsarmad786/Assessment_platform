module Assessments
  module SurveyResults
    class BaseController < ApplicationController
      include HasFilterableParams

      before_action :authenticate_user!, :find_organisation!, :load_assessment!,
        :ensure_assessment_is_paid!, :find_survey_type!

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

        # Rep's assessments
        if current_user.representative_for.present?
          assessments = assessments.or(
            Assessment.where(
              organisation: current_user.representative_for.last&.assessment&.organisation
            )
          )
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
        @organisation = current_user.organisation || current_user.viewable_organisation

        unless @organisation
          flash[:alert] = 'You must be signed in as the owner of an organisation '\
                          'or a representative of the organisation in order to '\
                          'view assessment results'
          redirect_to root_path
        end
      end

      # allow list
      def find_survey_type!
        @survey_type = if params[:survey_type] == 'staff'
          :staff
        elsif params[:survey_type] == 'student'
          :student
        end
      end
    end
  end
end
