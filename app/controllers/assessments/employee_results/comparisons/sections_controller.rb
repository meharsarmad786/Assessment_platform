module Assessments
  module EmployeeResults
    module Comparisons
      class SectionsController < ApplicationController
        before_action :authenticate_user!, :find_organisation!, :find_assessments!
        before_action :ensure_assessment_is_paid!, :set_comparison!

        around_action :silence_logs

        def show
          @section = Section.find params[:id]

          @aggregated_answers = AggregatedAnswer.where({
            assessment_id: @assessment.id,
            question_id: @section.questions
          })
          @previous_aggregated_answers = AggregatedAnswer.where({
            assessment_id: @previous_assessment.id,
            question_id: @section.questions.pluck(:old_question_id)
          })

          @important_questions = ImportantQuestions.new @assessment

          render 'assessments/employee_results/sections/show'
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
