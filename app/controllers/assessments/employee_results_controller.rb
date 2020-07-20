# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  before_action :authenticate_user!, :find_the_assessment

  # Display the employee results
  def index
    @employee_assessments = @assessment.employee_assessments
    @employee_assessment_overview = AssessmentOverview.new @employee_assessments
    @sections = Section.employee
  end

  private
  def find_the_assessment
    @assessment = current_user.owner_of.assessments.find(params[:assessment_id])
  end
end
