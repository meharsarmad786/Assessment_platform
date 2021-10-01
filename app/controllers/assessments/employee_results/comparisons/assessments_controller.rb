module Assessments
  module EmployeeResults
    module Comparisons
      class AssessmentsController < ApplicationController
        before_action :authenticate_user!, :find_organisation!, :find_assessments!,
          :ensure_assessment_is_paid!, :set_comparison!, :find_completed_assessments!

        around_action :silence_logs

        # Show the user an assessment comparison (year on year)
        # This might not be the right controller action but I'm doing my
        # best to refactor assessments#show, sections#show, and questions#show
        # in the context of comparisons for the sake of hotwire. It might not
        # be the best approach, let's see...
        def show
          # Redirect the user if their employees have not responded.
          if @assessment.employee_assessments.none? || @previous_assessment.employee_assessments.none?
            flash[:alert] = 'You cannot view the assessment results. No employees have responded yet.'
            redirect_to root_path
            return
          end

          @aggregated_answers = AggregatedAnswer.where assessment_id: @assessment.id
          @previous_aggregated_answers = AggregatedAnswer.where assessment_id: @previous_assessment.id

          # Fetch the sections for the assessment
          @sections = @assessment.employee_survey.sections.order(number: :asc)

          @important_questions = ImportantQuestions.new @assessment

          render 'assessments/employee_results/index'
        end

        private

        # TODO: These are copied _everywhere_
        def find_organisation!
          @organisation = current_user.owner_of || current_user.viewable_organisation

          unless @organisation
            flash[:alert] = 'You must be signed in as the owner of an organisation in order to view assessment results'
            redirect_to root_path
          end
        end

        def find_assessments!
          @assessment = @organisation.assessments.order(:created_at).last
          @previous_assessment = @organisation.assessments.order(:created_at).second_to_last
        end

        def set_comparison!
          @comparison = true
        end

        def find_completed_assessments!
          @completed_assessments = @organisation.assessments
            .joins(:assessment_transitions)
            .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
            .order(:created_at)
          @most_recent = @completed_assessments.order(:created_at).last
        end

        def silence_logs
          logger.debug 'Supressing noisy SQL logs...'
          ActiveRecord::Base.logger.silence { yield }
        end
      end
    end
  end
end
