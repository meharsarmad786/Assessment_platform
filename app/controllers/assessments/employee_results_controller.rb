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
    @aggregated_answers = AggregatedAnswer.where assessment_id: @assessment.id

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

    # Fetch SelfAssessmentOverview
    self_assessments = @assessment
      .self_assessments
      .submitted
      .includes(:submission)

    @self_assessment_overview = SelfAssessmentOverview.new(
      self_assessments, @assessment
    )
  end

  # Used for filtering the top 3/ bottom 3 demographics results - demographics-controller.js
  # PATCH /assessments/:assessment_id/employee_results/questions/:question_id/filtered_demographics
  def filtered_demographics
    @question = Question.find(params[:question_id])
    @section = @question.section
    @aggregated_answers = AggregatedAnswer.where(assessment: @assessment, question: @section.questions)
    @filters = params[:filters]
    @demographics_data = DemographicsData.all(@assessment, @question, @filters)

    render 'demographics_data', layout: false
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
