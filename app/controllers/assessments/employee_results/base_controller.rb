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

      # For old-school filtering
      def total
        # Sum number of responses
        @aggregated_answers.sum('num_of_responses')
      end

      # Use this in sub-classes to filter aggregated answers once you've
      # fetched them
      def filter_answers
        # This will go away when we remove this kind of filtering.
        # Check that there are enough results to even allow filtering.
        @filtering_available = total >= Rails.configuration.minimum_granularity

        @filter_fields = AggregatedAnswer.filterable_attributes
        if @filtering_available
          filters = {}
          @filter_fields.each do |field|
            filters[field] = params[field] if params[field].present?
          end
          @aggregated_answers = @aggregated_answers.where filters

          # Check again that they've not found the needle in the haystack
          if @aggregated_answers.any? && total < Rails.configuration.minimum_granularity
            @aggregated_answers = AggregatedAnswer.none
          end
        end
      end
    end
  end
end
