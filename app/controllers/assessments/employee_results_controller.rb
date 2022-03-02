# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  # TODO: This is v. similar to Assessments::SelfAssessmentResultsController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!
  before_action :ensure_assessment_is_paid!
  before_action :find_completed_assessments!, only: [:index]

  # This logs a _lot_. Until we reduce the SQL, silence the SQL.
  around_action :silence_logs

  helper_method :filterable_params

  # Display the employee results
  def index
    # Redirect the user if their employees have not responded.
    if @assessment.employee_assessments.none?
      flash[:alert] = 'You cannot view the assessment results. No employees '\
                      'have responded yet.'
      redirect_to root_path
      return
    end

    if !current_user.owner_of && !current_user.viewable_organisation
      @action_plan_items = @organisation.action_plan_items.where(created_by: current_user)
      @categories = @organisation.action_plan_summary_categories(current_user)
    else
      @action_plan_items = @organisation.action_plan_items
      @categories = @organisation.action_plan_summary_categories
    end

    set_locations_and_location!
    set_departments_and_department!

    @aggregated_answers = AggregatedAnswer.where assessment_id: @assessment.id
    # Pick a random question
    question = @aggregated_answers.limit(1).first.question
    @demographic_data = DemographicsData.all(@assessment, question, location: @location)
    @top_3_bottom_3_enabled = @demographic_data.count >= 6

    # Fetch the sections for the assessment
    @sections = @assessment.employee_survey.sections.order(number: :asc)

    @important_questions = ImportantQuestions.new @assessment
    @achievement_questions = AchievementQuestions.new @assessment

    # Fetch SelfAssessmentOverview
    self_assessments = @assessment
      .self_assessments
      .submitted
      .includes(:submission)

    @self_assessment_overview = SelfAssessmentOverview.new(
      self_assessments, @assessment
    )
  end

  private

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

  # Internal: Helper method to return filterable params so that dropdowns
  # can retain params e.g. filtering by department keeps any existing
  # location filter
  def filterable_params
    params.permit(:location, :department)
  end

  def set_locations_and_location!
    @locations = @assessment.locations
    if current_user.owner_of.present?
      @location = @locations.find(params[:location]) if params[:location].present?
    elsif current_user.representative_for.present?
      @locations = @locations.where(representative: current_user)
      @location = if params[:location].present?
        @locations.find(params[:location])
      else
        # NOTE: We lazy load the colour bars. By adding the location to the
        # params here, all the lazy loaded colour bars are scoped to the
        # first location. Is there a better way to do this? 🤔
        params[:location] = @locations.first.id
        @locations.first
      end
    end
  end

  def set_departments_and_department!
    @departments = @assessment.departments
    @department = @departments.find(params[:department]) if params[:department].present?
  end
end
