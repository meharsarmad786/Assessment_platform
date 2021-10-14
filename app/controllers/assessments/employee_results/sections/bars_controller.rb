module Assessments
  module EmployeeResults
    module Sections
      # Needs the same data as SectionsController but just displays bars.
      class BarsController < SectionsController
        before_action :load_aggregated_answers, :filter_answers

        # For displaying a proper bar of section results e.g. with numbers on it
        def show
          render layout: false
        end

        # For displaying a mini preview bar of section results e.g. on the dashboard
        def preview
          # These are never filtered
          render layout: false
        end

        private

        def load_aggregated_answers
          @aggregated_answers = @assessment.aggregated_answers
            .joins(:question)
            .where(questions: { section: @section })

          if current_user.owner_of.nil? && current_user.representative_for.present?
            @aggregated_answers = @aggregated_answers
              .where(location_id: current_user.representative_for)
          end

          if params[:location].present?
            @aggregated_answers = @aggregated_answers
              .where(location_id: params[:location])
          end
        end
      end
    end
  end
end
