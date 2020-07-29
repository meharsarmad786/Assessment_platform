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

    @filter_fields = AggregatedAnswer.column_names.map(&:to_sym).reject do |attribute|
      [:id, :assessment_id, :question_id,
        :answer_value_chosen_option].include? attribute
    end

    # Build the filters
    filters = { assessment_id: @assessment.id }
    @filter_fields.each do |field|
      filters[field] = params[field] if params[field].present?
    end

    # Fetch the aggregrated answers
    @agg_answers = AggregatedAnswer.where filters
    @agg_answers_overview = EmployeeAnswersOverview.new @agg_answers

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
