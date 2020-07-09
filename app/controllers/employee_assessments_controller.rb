# Responsible for handling the Employee Assessments, which are created when an
# employee signs up. Once they've completed the assessment, they are asked to
# provide some demographic details and the assessment is then decoupled from the
# employee to safeguard their anonymity.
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
    unless fields_all_present?
      flash.now[:alert] = 'Please complete all the questions'
      render :edit and return
    end

    ActiveRecord::Base.transaction do
      @employee_assessment.update!(employee_assessment_params)

      # Mark the submission as submitted
      @employee_assessment.submission.update!(submitted_at: Time.now)

      # Decouple the assessment from the employee for anonymity
      @employee_assessment.update!(employee_id: nil)

      redirect_to thank_you_path and return
    end

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, "Error submitting employee assessment #{@employee_assessment.id}"
    flash.now[:alert] = "Oops! Something went wrong submitting your assessment. Please try again."
    render :edit
  end

  private

  def employee_assessment_params
    params.require(:employee_assessment).permit(:sex, :gender, :sexuality,
      :religion, :parental_status, :disability, :belief_in_equal_opportunities)
  end

  def fields_all_present?
    %w(sex gender sexuality religion parental_status disability
    belief_in_equal_opportunities).all? {|param| employee_assessment_params[param].present? }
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
