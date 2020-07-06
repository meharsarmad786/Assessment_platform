class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_employee!, :find_assessment, :find_first_section
  before_action :find_assessment

  def new; end

  def create
    employee_assessment = current_employee.employee_assessments.create!
    Submission.create!(result: employee_assessment, assessment: @assessment)

    redirect_to employee_assessment_section_path(employee_assessment, @section.number)
  end

  private

  # This is a bit of a temporary hack for now.
  def find_assessment
    organisation = current_employee.organisation
    @assessment = organisation.assessments.order(created_at: :desc).first

    raise ActiveRecord::RecordNotFound unless @assessment
  end

  def find_first_section
    # Find the earliest section
    @section = Section.employee.order(number: :asc).first

    if !@section
      redirect_to root_url, alert: 'Sorry, you cannot complete an assessment at thi stime'
      return
    end
  end


end
