# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  include HasFilterableParams

  # TODO: This is v. similar to Assessments::SelfAssessmentResultsController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!
  before_action :ensure_assessment_is_paid!
  before_action :find_completed_assessments!, only: :index
  after_action :track_view_results, only: :index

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
    @demographics_data = DemographicsData.all(@assessment, question, department: @department, location: @location)
    @top_3_bottom_3_enabled = @demographics_data.count >= Rails.configuration.minimum_granularity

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

  def track_view_results
    MixpanelTracker.track_view_results(current_user, 'Employee assessment', request.remote_ip) unless current_admin
  end
end
