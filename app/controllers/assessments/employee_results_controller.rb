# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  before_action :authenticate_user!, :find_the_assessment

  # Display the employee results
  def index
    # Redirect the user if their employees have not responded.
    if @assessment.employee_assessments.none?
      flash[:alert] = "You cannot view the assessment results. No employees have responded yet."
      redirect_to root_path
      return
    end

    @employee_assessments = @assessment.employee_assessments
    @employee_assessment_overview = AssessmentOverview.new @employee_assessments
    @sections = Section.employee
  end

  private
  def find_the_assessment
    @assessment = current_user.owner_of.assessments.find(params[:assessment_id])
  end
end
