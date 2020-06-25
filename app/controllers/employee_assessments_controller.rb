class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new; end

  def create
    # Fake it 'til you make it
    employee_assessment = current_user.self_assessments.create!
    redirect_to employee_assessment_section_path(employee_assessment, 1)
  end
end
