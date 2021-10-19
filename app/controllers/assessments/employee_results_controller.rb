# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  # TODO: This is v. similar to Assessments::SelfAssessmentResultsController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!
  before_action :ensure_assessment_is_paid!
  before_action :find_completed_assessments!, only: [:index]
  before_action :find_aggregated_answers!, :find_demographics_data!, only: [:filter_single_assessment_demographics, :filter_two_assessments_demographics]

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
    # Pick a random question
    question = @aggregated_answers.limit(1).first.question
    @demographic_data = DemographicsData.all(@assessment, question)
    @top_3_bottom_3_enabled = @demographic_data.count >= 6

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

  # Used for filtering the demographics results for single assessments- demographics-controller.js
  # PATCH /assessments/:assessment_id/employee_results/questions/:question_id/filter_single_assessment_demographics
  def filter_single_assessment_demographics
    @top_3_bottom_3_enabled = @demographics_data.count >= 6

    begin
      render json: {
        'top_3_bottom_3_enabled' => @top_3_bottom_3_enabled,
        'top_3_bottom_3_html' => render_to_string(partial: 'demographics_data_single.html.haml'),
        'all_html' => render_to_string(partial: 'assessments/shared/results/all_demographics.html.haml', locals: { demographics: @demographics_data })
      }
    rescue ActionView::Template::Error
      render json: 'Something went wrong.', status: :internal_server_error
    end
  end

  # Used for filtering the top 3/ bottom 3 demographics results - demographics-controller.js
  # PATCH /assessments/:assessment_id/employee_results/questions/:question_id/filter_two_assessments_demographics
  def filter_two_assessments_demographics
    @comparison = true
    @top_3_bottom_3_enabled = @demographics_data.count >= 6
    current_year = Date.today.year
    year_of_assessment = filtered_demographics_params[:assessment_year].to_i
    @assessment = @organisation.assessments.where('extract(year from created_at) = ?', year_of_assessment).first # should only be one per year

    begin
      if @comparison && @question.old_question.present?
        if year_of_assessment == current_year
          # set comparison_assessment to last years assessment
          @comparison_assessment = @organisation.assessments.where('extract(year from created_at) = ?', year_of_assessment - 1).first
          @labels = [@comparison_assessment.created_at.year, @assessment.created_at.year]
          @sets = [DemographicsData.all(@comparison_assessment, @question.old_question, @filters), DemographicsData.all(@assessment, @question, @filters)]
        elsif year_of_assessment == current_year - 1
          # set comparison_assessment to the following years assessment
          @comparison_assessment = @organisation.assessments.where('extract(year from created_at) = ?', year_of_assessment + 1).first
          @labels = [@assessment.created_at.year, @comparison_assessment.created_at.year]
          @sets = [DemographicsData.all(@assessment, @question.old_question, @filters), DemographicsData.all(@comparison_assessment, @question, @filters)]
        else
          raise
        end

        @anchor_set = @sets.find { |set| set.assessment == @assessment }

        render json: {
          'top_3_bottom_3_enabled' => @top_3_bottom_3_enabled,
          'top_3_bottom_3_html' => render_to_string(partial: 'demographics_data_comparison.html.haml'),
          'all_html' => render_to_string(partial: 'assessments/shared/results/demographics/compare_all_demographics.html.haml', locals: { set: @anchor_set, sets: @sets, labels: @labels }) # is the set the anchor?
        }
      else
        render json: 'Something went wrong.', status: :internal_server_error
      end
    rescue ActionView::Template::Error
      render json: 'Something went wrong.', status: :internal_server_error
    end
  end

  private

  def find_aggregated_answers!
    @question = Question.find(filtered_demographics_params[:question_id])
    @section = @question.section
    @aggregated_answers = AggregatedAnswer.where(assessment: @assessment, question: @section.questions)
  end

  def find_demographics_data!
    @filters = filtered_demographics_params.dig(:employee_result, :filters)
    @demographics_data = DemographicsData.all(@assessment, @question, @filters)
  end

  def filtered_demographics_params
    params.permit({ employee_result: { filters: [] } }, :question_id, :assessment_year)
  end

  def total(aggregated_answers, question)
    # Sum number of responses
    aggregated_answers.where(question: question).sum('num_of_responses')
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
