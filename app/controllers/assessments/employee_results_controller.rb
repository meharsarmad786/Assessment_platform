# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  # TODO: This is v. similar to Assessments::SelfAssessmentResultsController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!
  before_action :ensure_assessment_is_paid!
  before_action :find_completed_assessments!, only: [:index]

  # This logs a _lot_. Until we reduce the SQL, silence the SQL.
  around_action :silence_logs

  # Display the employee results
  def index
    # Redirect the user if their employees have not responded.
    if @assessment.employee_assessments.none?
      flash[:alert] = 'You cannot view the assessment results. No employees '\
                      'have responded yet.'
      redirect_to root_path
      return
    end
    @locations = @assessment.locations
    @departments = @assessment.departments
    @filter_fields = AggregatedAnswer.filterable_attributes
    @aggregated_answers = AggregatedAnswer.where assessment_id: @assessment.id

    # Check that there are enough results to even allow filtering.
    @filtering_available = total >= Rails.configuration.minimum_granularity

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

    # Fetch the sections for the assessment
    @sections = Section.employee.joins(:survey)
      .where(survey: { id: @assessment.employee_survey, organisation_type: @organisation.organisation_type })
      .order(number: :asc)

    @important_questions = ImportantQuestions.new @assessment

    # Check for Location filters when fetching self-assessments
    filters = { assessment_id: @assessment.id }
    if params['location_id'].present?
      filters[:location_id] = params['location_id']
    end

    # Slice available demographics in half to show in filters
    demographics = EmployeeAssessment.demographics_by_version(@assessment.employee_survey.demographics_version)

    # Filter out ones we know are not allowed to be filtered. This is a bit of
    # a hack but all of this filtering logic is going away soon anyway.
    demographics.filter! { |key, _| AggregatedAnswer.filterable_attributes.include? key.to_sym }

    @left_demographics, @right_demographics =
      demographics.each_slice((demographics.size / 2.0).round).to_a

    # Fetch SelfAssessmentOverview
    self_assessments = @assessment
      .self_assessments
      .submitted
      .includes(:submission)
      .where(submissions: filters)

    @self_assessment_overview = SelfAssessmentOverview.new(
      self_assessments, @assessment
    )
  end

  # This route is used to fetch the employee results for a section,
  # using hotwire.
  def section
    @section = Section.find(params[:section_id])
    section_rec_ids = []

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
        section_rec_ids << recommendation.id
        hash[recommendation.question_id] ||= []
        hash[recommendation.question_id] << recommendation
      end

    @action_plan_rec_ids = ActionPlanItem
      .where(
        organisation: @organisation,
        recommendation_id: section_rec_ids
      )
      .pluck(:recommendation_id)

    filters = {
      assessment_id: @assessment.id,
      question_id: @section.questions
    }
    AggregatedAnswer.filterable_attributes.each do |field|
      filters[field] = params[field] if params[field].present?
    end

    @aggregated_answers = AggregatedAnswer.where filters

    @important_questions = ImportantQuestions.new @assessment

    resource_type = @organisation.school? ? 'Education' : 'Business'
    @resources = Resource.all resource_type
    render 'section_frame'
  end

  private

  def total
    question_id = @aggregated_answers.last.question_id
    answers_for_question = @aggregated_answers.select do |agg_answer|
      agg_answer.question_id == question_id
    end
    answers_for_question.sum(&:num_of_responses)
  end

  def find_organisation!
    @organisation = current_user.owner_of || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'in order to view assessment results'
      redirect_to root_path
    end
  end

  def find_assessment!
    @assessment = @organisation.assessments.find params[:assessment_id]
  end

  def find_completed_assessments!
    @completed_assessments = @organisation.assessments
      .joins(:assessment_transitions)
      .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
      .order(:created_at)
  end

  def silence_logs
    logger.debug 'Supressing noisy SQL logs...'
    ActiveRecord::Base.logger.silence { yield }
  end
end
