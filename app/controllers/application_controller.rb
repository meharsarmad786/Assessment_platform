class ApplicationController < ActionController::Base
  include Devise::Controllers::Rememberable
  before_action :authenticate_with_balrog! if ENV['BALROG']
  before_action :authenticate_with_otp!
  before_action :decide_available_navbar_items
  protect_from_forgery prepend: true

  # Show rack-mini-profiler in review apps, or in any app if the current user is
  # a developer
  before_action do
    if ENV['HEROKU_PR_NUMBER'].present? || current_user&.developer?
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

    @show_dashboard_link = true

    organisation = current_user.organisation

    # There are some weird edge cases where a user might have no
    # organisation, particularly some of our tests.
    return unless organisation

    # This link is only for organisation owners, they can request student surveys if they are not enabled yet
    @show_request_student_survey_links = if current_user.owner? && !organisation.student_surveys_enabled?
      true
    else
      false
    end

    current_assessment = organisation.current_assessment
    # If student surveys are enabled, show link to the results
    @show_student_results_link = organisation.student_surveys_enabled?
    # But only enable it once the student surveys are processed!
    @student_results_link_enabled = organisation.student_surveys_enabled? && current_assessment&.student_surveys_processed?

    # Can only see training hub once current assessment has been paid for
    @show_training_hub_link = if current_assessment&.in_state?('unpaid')
      false
    else
      true
    end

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

    # If we have a user, and they should sign in with 2FA, redirect them.
    return redirect_to one_time_password_path if current_user&.should_sign_in_with_2fa?

    # If we have a user, but they've never entered an OTP, redirect them to
    # set up.
    if current_user.present? && current_user.last_otp_at.nil?
      flash[:alert] = 'You must finish setting up two-factor authentication before continuing.'
      redirect_to new_otp_secret_path
    end
  end

  # Sign an employee in by storing their ID in the session
  def sign_in_employee(employee, remember: false)
    # Sign out the current user, otherwise it might start feeling a bit...
    # weird...
    sign_out :user if user_signed_in?
    sign_in employee
    remember_me(employee) if remember
  end

  # So that Rollbar can report on either the user or the employee.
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
    current_employee&.organisation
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
