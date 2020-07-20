class Employees::ResultsController < ApplicationController
  before_action :authenticate_user!

  def show
    # TODO: This is wip. It should be scoped to the assessment.
    # params[:id] contains the assessment id.
    @employee_assessments = EmployeeAssessment.submitted

    @employee_assessment_overview = AssessmentOverview.new @employee_assessments

    @sections = Section.employee
  end

end
