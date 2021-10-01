module Assessments
  module EmployeeResults
    module Comparisons
      class QuestionsController < ApplicationController
        before_action :authenticate_user!, :find_organisation!, :find_assessments!,
          :find_question
        before_action :ensure_assessment_is_paid!, :set_comparison!

        around_action :silence_logs

        # TODO: Stop using @comparison and start using separate views where
        # it makes sense
        def show
          # TODO: Don't let this render if the question isn't a likert/likert_na

          # TODO: Copy-pasted from main questions controller
          @recommendations = @question
            .recommendations
            .where('position < 4')
            .select(<<~SQL.squish)
              *,
              (
                SELECT 1
                FROM action_plan_items
                WHERE organisation_id = #{@organisation.id}
                AND recommendation_id = recommendations.id
              ) AS on_action_plan
            SQL

          render 'assessments/employee_results/questions/details/likert', layout: false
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

        # Borrowed from non-comparison questions controller
        def find_question
          @question = @assessment.employee_survey.questions.find params[:id]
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
