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

    @employee_assessments = @assessment.employee_assessments

    if params[:genders].present?
      @employee_assessments = @employee_assessments.where(gender: params[:genders])
    end

    @employee_assessment_overview = AssessmentOverview.new @employee_assessments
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
