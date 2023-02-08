module Assessments::ResultsConcern
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!, :find_organisation!, :find_assessment!
    before_action :ensure_assessment_is_paid!
    before_action :find_completed_assessments!, only: :index
    after_action :track_view_results, only: :index

    # This logs a _lot_. Until we reduce the SQL, silence the SQL.
    around_action :silence_logs
  end

  # Redirect the user if the participants of have not responded.
  def redirect_if_no_responses_to_surveys(surveys)
    if surveys.none?
      flash[:alert] = 'You cannot view the survey results, there are no responses yet.'
      redirect_to root_path and return true
    end
  end

  def set_action_plan_variables
    if !current_user.owner_of && !current_user.viewable_organisation
      @action_plan_items = @organisation.action_plan_items.where(created_by: current_user)
      @categories = @organisation.action_plan_summary_categories(current_user)
    else
      @action_plan_items = @organisation.action_plan_items
      @categories = @organisation.action_plan_summary_categories
    end
  end

  def set_location_and_department
    set_locations_and_location!
    set_departments_and_department!
  end

  def find_aggregated_answers!(aggregated_answers_scope:)
    @aggregated_answers = AggregatedAnswer.send(aggregated_answers_scope).where assessment_id: @assessment.id
  end

  def set_demographics_data(demographics, aggregated_answers_scope:)
    question = @aggregated_answers.limit(1).first.question
    @demographics_data = DemographicsData.all(
      @assessment,
      question,
      demographics,
      department: @department,
      location: @location,
      aggregated_answers_scope: aggregated_answers_scope
    )
    @top_3_bottom_3_enabled = @demographics_data.count >= Rails.configuration.minimum_granularity
  end

  def set_sections
    @sections = @assessment.employee_survey.sections.order(number: :asc)
  end

  def setup_important_and_achievement_questions!(demographics, aggregated_answers_scope:)
    @important_questions = ImportantQuestions.new(@assessment, demographics, aggregated_answers_scope: aggregated_answers_scope)
    @achievement_questions = AchievementQuestions.new(@assessment, demographics)
  end

  def set_self_assessment_overview
    self_assessments = @assessment
      .self_assessments
      .submitted
      .includes(:submission)

    @self_assessment_overview = SelfAssessmentOverview.new(
      self_assessments, @assessment
    )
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

  def track_view_results
    MixpanelTracker.track_view_results(current_user, 'Employee assessment', request.remote_ip) unless current_admin
  end
end
