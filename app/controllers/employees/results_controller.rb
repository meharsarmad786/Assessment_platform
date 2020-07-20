# Handles showing the results to the employee assessment to the owner.
class Employees::ResultsController < ApplicationController
  before_action :authenticate_user!, :ensure_user_is_owner_of_assessment

  # Display the employee results
  def index
    @employee_assessments = Assessment.find(params[:employee_assessment_id]).employee_assessments
    @employee_assessment_overview = AssessmentOverview.new @employee_assessments
    @sections = Section.employee
  end

  private
  def ensure_user_is_owner_of_assessment
    unless current_user.owner_of == Assessment.find(params[:employee_assessment_id]).organisation
      redirect_to root_path
    end
  end
end
