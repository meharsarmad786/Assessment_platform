class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_employee!, :find_first_section
  before_action :find_assessment, only: [:new, :create]
  before_action :find_employee_assessment, only: [:edit, :update]

  def new; end

  def create
    employee_assessment = current_employee.employee_assessments.create!
    Submission.create!(result: employee_assessment, assessment: @assessment)

    redirect_to employee_assessment_section_path(employee_assessment, @section.number)
  end

  def edit; end

  # Updates the employee assessment with the employee's demographic details, as
  # as well as marking the submission as submitted.
  def update
    if employee_assessment_params.values.any? &:empty?
      flash[:alert] = 'Please complete all the questions'
      render :edit and return
    end

    if @employee_assessment.update(employee_assessment_params) &&
      @employee_assessment.submission.update(submitted_at: Time.now)
      flash[:notice] = 'Thank you for completing your assessment'
      redirect_to root_path
    else
      render :edit
    end
  end

  private

  def employee_assessment_params
    params.require(:employee_assessment).permit(:sex, :gender, :sexuality,
      :religion, :parental_status, :disability, :belief_in_equal_opportunities)
  end

  def find_employee_assessment
    @employee_assessment = current_employee.employee_assessments.find params[:id]
  end

  def find_assessment
    organisation = current_employee.organisation
    # This is a bit of a temporary hack for now.
    @assessment = organisation.assessments.order(created_at: :desc).first

    raise ActiveRecord::RecordNotFound unless @assessment
  end

  def find_first_section
    # Find the earliest section
    @section = Section.employee.order(number: :asc).first

    if !@section
      redirect_to root_url, alert: 'Sorry, you cannot complete an assessment at this time'
      return
    end
  end

end
