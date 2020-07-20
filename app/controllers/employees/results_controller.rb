class Employees::ResultsController < ApplicationController
  before_action :authenticate_user!, :ensure_user_is_owner_of_assessment

  def show
    @employee_assessments = Assessment.find(params[:id]).employee_assessments

    @employee_assessment_overview = AssessmentOverview.new @employee_assessments

    @sections = Section.employee
  end

  private
  def ensure_user_is_owner_of_assessment
    unless current_user.owner_of == Assessment.find(params[:id]).organisation
      redirect_to root_path
    end
  end
end
