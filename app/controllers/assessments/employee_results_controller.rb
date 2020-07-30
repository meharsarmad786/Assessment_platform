# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  # TODO: This is v. similar to Assessments::SelfAssessmentResultsController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!

  # Display the employee results
  def index
    # Redirect the user if their employees have not responded.
    if @assessment.employee_assessments.none?
      flash[:alert] = "You cannot view the assessment results. No employees have responded yet."
      redirect_to root_path
      return
    end

    @filter_fields = AggregatedAnswer.filterable_attributes

    # Build the filters
    filters = { assessment_id: @assessment.id }
    @filter_fields.each do |field|
      filters[field] = params[field] if params[field].present?
    end

    # Fetch the aggregrated answers
    @agg_answers = AggregatedAnswer.where filters
    @agg_answers_overview = EmployeeAnswersOverview.new @agg_answers

    # Stop the user filtering too granularly
    unless @agg_answers.none?
      puts '@agg_answers'
      p @agg_answers
      # TODO: This is just temporary until we actually remove too-granular data
      question_id = @agg_answers.first.question_id
      puts 'question_id'
      p question_id
      answers_for_question = @agg_answers.select { |agg_answer| agg_answer.question_id == question_id }
      puts 'answers_for_question'
      p answers_for_question
      total = answers_for_question.sum { |agg_answer| agg_answer.count }
      puts 'total'
      p total
      puts 'minimum_granularity'
      p Rails.configuration.minimum_granularity
      @agg_answers = AggregatedAnswer.none if total < Rails.configuration.minimum_granularity
    end

    # Fetch the sections
    @sections = Section.employee
  end

  private
  def find_organisation!
    @organisation = current_user.owner_of
    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation in order to view assessment results'
      redirect_to root_path
    end
  end

  def find_assessment!
    @assessment = @organisation.assessments.find params[:assessment_id]
  end
end
