# For rendering the details of a question (with AJAX)
class Assessments::EmployeeResults::QuestionsController < ApplicationController
  # Pinched from Questions::BarsController
  before_action :authenticate_user!, :find_organisation!, :load_assessment, :load_question, :load_aggregated_answers

  def show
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

    @important_questions = ImportantQuestions.new @assessment

    resource_type = @organisation.school? ? 'Education' : 'Business'
    @resources = Resource.all(resource_type).for_question(@question)

    if @question.likert? || @question.likert_na?
      render 'assessments/employee_results/questions/details/likert', layout: false
    elsif @question.tick?
      # Construct the table data
      @table = TickboxPivotTable.new @aggregated_answers
      render 'assessments/employee_results/questions/details/tick', layout: false
    end
  end

  private

  # You can view section bars for an assessment if:
  # - you're the owner
  # - you're a viewer
  #
  # TODO: I'm probably going to need this some more and maybe it could become
  # a query class, or method on user, or something.
  def load_assessment
    # Compose together...
    assessments = Assessment.none

    # Owned assessments
    if current_user.owner_of.present?
      assessments = Assessment.where(organisation: current_user.owner_of)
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

  def load_question
    @question = @assessment.employee_survey.questions.find params[:id]
  end

  def load_aggregated_answers
    @aggregated_answers = @assessment.aggregated_answers.where(question: @question)
  end

  # For old-school filtering
  def total
    # Sum number of responses
    @aggregated_answers.sum('num_of_responses')
  end

  # Copied from EmployeeResultsController
  def find_organisation!
    @organisation = current_user.owner_of || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'in order to view assessment results'
      redirect_to root_path
    end
  end
end
