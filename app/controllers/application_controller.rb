class ApplicationController < ActionController::Base
  before_action :authenticate_with_balrog! if ENV["BALROG"]
  before_action :authenticate_with_otp!
  before_action :decide_available_navbar_items
  protect_from_forgery prepend: true

  # Show rack-mini-profiler in review apps, or in any app if the current user is
  # a developer
  before_action do
    if ENV["HEROKU_PR_NUMBER"].present? || current_user&.developer?
      Rack::MiniProfiler.authorize_request
    end
  end

  protected

  # Our new global navigation has a bunch of items that are only available
  # For certain users in certain circumstances
  def decide_available_navbar_items
    # No items for logged out users
    return unless current_user || current_employee
    # No navbar items are available for employees right now. Sometimes people
    # can be in weird situations where they are logged in as both an employee
    # and a user, especially people kicking the tires. So only disable all
    # links if there's also no current user
    return if current_employee && !current_user

    # Can definitely see the training hub
    @show_training_hub_link = true
    @show_dashboard_link = true

    organisation = current_user.organisation

    # There are some weird edge cases where a user might have no
    # organisation, particularly some of our tests.
    return unless organisation

    # If org has at least one completed assessment, everything is visible.
    if organisation.assessments.in_state('employee_assessment_processed').any?
      @show_employee_results_link = true
      @show_self_assessment_results_link = true
      @show_action_plan_link = true
      return
    end

    # If org has at least one completed assessment with a self-assessment,
    # that's visible
    if organisation.assessments.in_state('self_assessment_closed', 'employee_assessment_launched', 'employee_assessment_closed').any?
      @show_self_assessment_results_link = true
    end
  end

  # Ask a user to input a one-time password, if they have them enabled (i.e. if
  # they are an admin) and haven't entered one in a while.
  def authenticate_with_otp!
    # If there is a current_admin, we assume the Admin is impersonating the user.
    return if admin_signed_in?

    if current_user&.should_sign_in_with_2fa?
      redirect_to one_time_password_path
    end
  end

  # TODO: Might want to move all this employee stuff into a file.

  # Sign an employee in by storing their ID in the session
  def sign_in_employee(employee)
    # Sign out the current user, otherwise it might start feeling a bit...
    # weird...
    sign_out :user if user_signed_in?
    session[:current_employee_id] = employee.id
  end

  # Get the current employee, if they're signed in.
  # Weird things may happen if the user is signed in as a representative.
  # Beware!
  def current_employee
    return @current_employee if @current_employee

    return nil unless session[:current_employee_id]

    @current_employee = Employee.find_by id: session[:current_employee_id]
  end

  def authenticate_employee!
    redirect_to root_url, alert: 'You must be signed in as an employee of an organisation do that' unless current_employee
  end

  # So that Rollbar can report on either the user or the employee.
  def current_rollbar_user
    current_user || current_employee
  end

  # Same same.
  def current_intercom_user
    current_rollbar_user
  end

  def current_intercom_company
    if current_user
      current_user.owner_of || current_user.representative_for
    end
    if current_employee
      current_employee.organisation
    end
  end

  # intercom_rails_auto_include is called by the intercom gem, but we don't
  # want to call the callback if the requests are from an admin.
  def intercom_rails_auto_include
    super if admin_signed_in?
  end

  def ensure_assessment_is_paid!
    redirect_to root_path if @assessment.in_state? :unpaid
  end
end
