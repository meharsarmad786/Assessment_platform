# Responsible for handling survey sections within Employee Assessments.
class Employees::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_user!

  def show
    @employee_assessment = current_user.employee_assessments.find params[:employee_assessment_id]
    @sections = Section.where(survey: :employee).includes(:questions)
    # Initialize with the first section.
    @current_section = @sections.first
  end
end
