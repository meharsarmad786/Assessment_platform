module Assessments
  module EmployeeResults
    module Sections
      # Needs the same data as SectionsController but just displays bars.
      class BarsController < SectionsController
        # For displaying a proper bar of section results e.g. with numbers on it
        def show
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

          render layout: false
        end

        # For displaying a mini preview bar of section results e.g. on the dashboard
        def preview
          # These are never filtered
          render layout: false
        end
      end
    end
  end
end
