module Assessments
  module SurveyResults
    class BaseController < ApplicationController
      include HasFilterableParams
      include HasSurveyResults

      before_action :authenticate_user!
      before_action :find_organisation!
      before_action :load_assessment!
      before_action :ensure_assessment_is_paid!
      before_action :find_survey_type!
      before_action -> { find_survey_result!(@assessment, @survey_type) }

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
    end
  end
end
