# Handles showing the results to the employee assessment to the owner.
class Assessments::SurveyResultsController < ApplicationController
  include HasFilterableParams
  # This logs a _lot_. Until we reduce the SQL, silence the SQL.
  around_action :silence_logs

  before_action :authenticate_user!, :find_organisation!, :find_assessment!, :find_survey_type!,
    :find_survey_result!, :ensure_assessment_is_paid!, :find_surveys!, :find_survey!, :find_sections!
  before_action :find_completed_assessments!, only: :index

  after_action :track_view_results, only: :index

  def index
    return if redirect_if_no_responses_to_surveys

    set_action_plan_variables
    set_locations_and_location!
    # Student surveys don't currently support groups (departments)
    set_departments_and_department! unless @survey_type == 'student'

    find_aggregated_answers!(aggregated_answers_scope: @survey_type)
    set_demographics_data(demographics, aggregated_answers_scope: @survey_type)

    setup_important_and_achievement_questions!(demographics, aggregated_answers_scope: @survey_type)
    set_self_assessment_overview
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
    @assessment = @organisation.assessments.find(params[:assessment_id])
  end

  def find_survey_type!
    if SurveyResult.valid_types.include?(params[:survey_type])
      # to_sym to align with enums and AggAns scopes
      @survey_type = params[:survey_type].to_sym
    else
      redirect_to root_path, alert: 'Invalid survey type'
    end
  end

  def find_survey_result!
    @survey_result = SurveyResult.new(@survey_type)
  end

  def find_surveys!
    @surveys = if @survey_type == :staff
      @assessment.staff_surveys
    elsif @survey_type == :student
      @assessment.student_surveys
    end
  end

  def find_survey!
    @survey = if @survey_type == :staff
      @assessment.employee_survey
    elsif @survey_type == :student
      @assessment.student_survey
    end
  end

  def find_sections!
    @sections = @survey.sections.order(number: :asc)
  end

  def find_completed_assessments!
    @completed_assessments = @organisation.assessments
      .joins(:assessment_transitions)
      .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
      .order(:created_at)
  end

  # Redirect the user if the participants of have not responded.
  def redirect_if_no_responses_to_surveys
    if @surveys.submitted.none?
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

  def demographics
    if @survey_type == :staff
      StaffSurvey.demographics_filterable
    elsif @survey_type == :student
      StudentSurvey.demographics_filterable
    end
  end

  def track_view_results
    if @survey_type == :staff
      MixpanelTracker.track_view_results(current_user, 'Employee assessment', request.remote_ip) unless current_admin
    elsif @survey_type == :student
      MixpanelTracker.track_view_results(current_user, 'Student survey', request.remote_ip) unless current_admin
    end
  end

  def silence_logs
    logger.debug 'Supressing noisy SQL logs...'
    ActiveRecord::Base.logger.silence { yield }
  end
end
