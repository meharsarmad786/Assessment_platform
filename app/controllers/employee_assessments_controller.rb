# Responsible for handling the Employee Assessments, which are created when an
# employee signs up. Once they've completed the assessment, they are asked to
# provide some demographic details and the assessment is then decoupled from the
# employee to safeguard their anonymity.
class EmployeeAssessmentsController < ApplicationController
  before_action :authenticate_employee!, :find_assessment_and_organisation, :find_first_section
  before_action :find_employee_assessment, only: [:edit, :update]
  before_action :find_departments, :find_locations, except: [:edit, :update]

  # Landing page for employees that have just clicked their magic link.
  def landing_page; end

  # Only employees who must give their location and/or department will see this
  # page.
  def new
    @employee_assessment = current_employee.employee_assessments.new

    # 🌈
    render layout: 'rainbow'
  end

  # Create a submission and kick the employee off into the survey.
  # If the assessment has locations & departments, they'll have picked one
  # of those, too.
  def create
    # If the employee has already submitted an assessment,
    if current_employee.has_submitted_for?(@organisation.current_assessment)
      redirect_to root_url, alert: "An assessment has already been submitted for that email address."
      return
    end

    employee_assessment = current_employee.employee_assessments.create!

    if params[:location_id].present?
      location = @locations.find params[:location_id]
    end

    if params[:department_id].present?
      department = @departments.find params[:department_id]
    end

    Submission.create! do |s|
      s.result = employee_assessment
      s.location = location
      s.department = department
      s.assessment = @assessment
    end

    redirect_to employee_assessment_section_path(employee_assessment, @section.number)
  end

  # Fetchs the correct demographics for the survey.
  def edit
    @demographics_version = @assessment.employee_survey.demographics_version
    @demographics = EmployeeAssessment.demographics_by_version(@demographics_version)
  end

  # Updates the employee assessment with the employee's demographic details, as
  # as well as marking the submission as submitted.
  def update
    unless fields_all_present?
      flash[:alert] = 'Please complete all the questions'
      redirect_to edit_employee_assessment_url and return
    end

    ActiveRecord::Base.transaction do
      @employee_assessment.update!(employee_assessment_params)

      # Mark the submission as submitted
      @employee_assessment.submission.update!(submitted_at: Time.now)

      # DEPRECATION WARNING: Using `return`, `break` or `throw` to exit a transaction block is
      # deprecated without replacement. If the `throw` came from
      # `Timeout.timeout(duration)`, pass an exception class as a second
      # argument so it doesn't use `throw` to abort its block. This results
      # in the transaction being committed, but in the next release of Rails
      # it will rollback.
      redirect_to thank_you_path
    end

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, "Error submitting employee assessment #{@employee_assessment.id}"
    flash.now[:alert] = "Oops! Something went wrong submitting your assessment. Please try again."
    render :edit
  end

  private

  def employee_assessment_params
    params.require(:employee_assessment).permit(EmployeeAssessment::ALL_DEMOGRAPHICS)
  end

  def fields_all_present?
    case @assessment.employee_survey.demographics_version
    when "v1"
      fields = %w(sex gender sexuality ethnic_group religion
        parental_status disability belief_in_equal_opportunities)
    when "v2"
      # All demos minus optional ones and ones removed from V2
      fields = EmployeeAssessment::ALL_DEMOGRAPHICS - [:belief_in_equal_opportunities, :disability_declared, :identifies_disability_as, :pregnancy]
    else
      raise "Unknown demographics version"
    end
    fields.all? {|param| employee_assessment_params[param].present? }
  end

  def find_employee_assessment
    @employee_assessment = current_employee.employee_assessments.find params[:id]
  end

  def find_assessment_and_organisation
    @organisation = current_employee.organisation
    @assessment = @organisation.current_assessment

    raise ActiveRecord::RecordNotFound unless @assessment

    # The assessment must be in the correct state.
    unless @assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end

  def find_locations
    @locations = @assessment.locations
  end

  def find_departments
    @departments = @assessment.departments
  end

  def find_first_section
    # Find the earliest section
    @section = Section.employee.where(survey: @assessment.employee_survey)
      .order(number: :asc)
      .first

    if !@section
      redirect_to root_url, alert: 'Sorry, you cannot complete an assessment at this time'
      return
    end
  end

end
