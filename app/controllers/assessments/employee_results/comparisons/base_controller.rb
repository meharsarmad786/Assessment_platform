module Assessments
  module EmployeeResults
    module Comparisons
      class BaseController < ApplicationController
        before_action :authenticate_user!, :find_organisation!, :find_assessments!,
          :ensure_assessment_is_paid!, :set_comparison!

        private

        def find_organisation!
          @organisation = current_user.owner_of || current_user.viewable_organisation

          unless @organisation
            flash[:alert] = 'You must be signed in as the owner or viewer of an organisation in order to view assessment results'
            redirect_to root_path
          end
        end

        def find_assessments!
          @assessment = @organisation.assessments.order(:created_at).last
          @comparison_assessment = @organisation.assessments.order(:created_at).second_to_last
        end

        def set_comparison!
          @comparison = true
        end
      end
    end
  end
end
