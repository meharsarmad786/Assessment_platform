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
    @sections = @assessment.employee_survey.sections.order(number: :asc)

    @important_questions = ImportantQuestions.new @assessment

    if current_user.owner_of.present?
      @location = Location.find(params[:location]) if params[:location].present?
    elsif current_user.representative_for.present?
      @locations = @locations.where(representative: current_user)
      @location = if params[:location].present?
        Location.find(params[:location])
      else
        # NOTE: We lazy load the colour bars. By adding the location to the
        # params here, all the lazy loaded colour bars are scoped to the
        # first location. Is there a better way to do this? 🤔
        params[:location] = @locations.first.id
        @locations.first
      end
    end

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

  private

  def total
    # Pick a random question
    question_id = @aggregated_answers.limit(1).first.question_id

    # Sum number of responses
    @aggregated_answers.where(question_id: question_id).sum('num_of_responses')
  end

  def find_organisation!
    @organisation = current_user.organisation || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'or a representative of the organisation in order to '\
                      'view assessment results'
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
