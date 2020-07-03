class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_employee!
  before_action :find_assessment

  def new; end

  def create
    employee_assessment = current_employee.employee_assessments.create!
    Submission.create!(result: employee_assessment, assessment: @assessment)
    redirect_to employee_assessment_section_path(employee_assessment, 1)
  end

  private

  # This is a bit of a temporary hack for now.
  def find_assessment
    organisation = current_employee.organisation
    @assessment = organisation.assessments.order(created_at: :desc).first

    raise ActiveRecord::RecordNotFound unless @assessment
  end
end
