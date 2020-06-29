class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new; end

  def create
    employee_assessment = current_user.employee_assessments.create!
    redirect_to employee_assessment_section_path(employee_assessment, 1)
  end
end
