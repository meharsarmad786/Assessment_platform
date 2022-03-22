module Assessments
  module EmployeeResults
    module Sections
      # Needs the same data as SectionsController but just displays bars.
      class BarsController < SectionsController
        # For displaying a proper bar of section results e.g. with numbers on it
        def show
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
