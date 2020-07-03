class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment, only: [:new, :create]

  def new; end

  def create
    employee_assessment = current_user.employee_assessments.create!
    Submission.create!(result: employee_assessment, assessment: @assessment)
    redirect_to employee_assessment_section_path(employee_assessment, 1)
  end

  def edit
  end

  private

  def find_assessment
    @assessment = Assessment.find params[:assessment_id]
  end
end
