module Assessments
  module EmployeeResults
    class ComparisonsController < ApplicationController
      before_action :authenticate_user!, :find_organisation!, :find_assessments!
      before_action :ensure_assessment_is_paid!, :set_comparison!
      before_action :find_completed_assessments!, only: [:index]

      def index
        # Redirect the user if their employees have not responded.
        if @assessment.employee_assessments.none? || @previous_assessment.employee_assessments.none?
          flash[:alert] = 'You cannot view the assessment results. No employees have responded yet.'
          redirect_to root_path
          return
        end

        @locations = @assessment.locations
        @departments = @assessment.departments
        @filter_fields = AggregatedAnswer.filterable_attributes
        @aggregated_answers = AggregatedAnswer.where assessment_id: @assessment.id
        @previous_aggregated_answers = AggregatedAnswer.where assessment_id: @previous_assessment.id

        # Fetch the sections for the assessment
        @sections = Section.employee.joins(:survey)
          .where(survey: { id: @assessment.employee_survey, organisation_type: @organisation.organisation_type })
          .order(number: :asc)

        @important_questions = ImportantQuestions.new @assessment

        # Slice available demographics in half to show in filters
        # TODO: This can all be deleted once we get rid of the filters.
        demographics = EmployeeAssessment.demographics_by_version(@assessment.employee_survey.demographics_version)

        # Filter out ones we know are not allowed to be filtered. This is a bit of
        # a hack but all of this filtering logic is going away soon anyway.
        demographics.filter! { |key, _| AggregatedAnswer.filterable_attributes.include? key.to_sym }

        @left_demographics, @right_demographics =
          demographics.each_slice((demographics.size / 2.0).round).to_a

        render 'assessments/employee_results/index'
      end

      # This route is used to fetch the employee results for a section,
      # using hotwire.
      def section
        @section = Section.find(params[:section_id])

        # NOTE: This will be simpler when we implement a carousel.
        # Make the relationship ordered, and then include that.
        @recommendations_for = Recommendation
          .from(<<~SQL.squish)
            (
              SELECT *,
              ROW_NUMBER() OVER (
                PARTITION BY question_id
                ORDER BY position ASC
              ) FROM recommendations
            ) AS recommendations
          SQL
          .where('row_number < 4')
          .where(question_id: @section.questions)
          .each_with_object({}) do |recommendation, hash|
            hash[recommendation.question_id] ||= []
            hash[recommendation.question_id] << recommendation
          end

        filters = {
          assessment_id: @assessment.id,
          question_id: @section.questions
        }
        AggregatedAnswer.filterable_attributes.each do |field|
          filters[field] = params[field] if params[field].present?
        end

        @aggregated_answers = AggregatedAnswer.where filters

        filters[:assessment_id] = @previous_assessment.id
        filters[:question_id] = @section.questions.map(&:old_question)
        @previous_aggregated_answers = AggregatedAnswer.where filters

        @important_questions = ImportantQuestions.new @assessment

        resource_type = @organisation.school? ? 'Education' : 'Business'
        @resources = Resource.all resource_type

        render 'assessments/employee_results/section_frame'
      end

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
    end
  end
end
