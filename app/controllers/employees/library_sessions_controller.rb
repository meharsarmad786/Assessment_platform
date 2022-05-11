# Handle employees signing in (via magic link) to the library
class Employees::LibrarySessionsController < ApplicationController
  include ::MagicLinks::Validation
  # Make sure we don't try and verify some kind of rep/admin with OTP;
  # we'll sign them out in a minute.
  skip_before_action :authenticate_with_otp!

  # Employees come to this via a magic link in an email. It signs them in
  # and logs them into the library.
  #
  # For the time being magic links are re-usable. They should probably be
  # single use. There is a ticket to do that here:
  # https://www.pivotaltracker.com/story/show/180045874
  def new
    organisation, email = validate(params[:token])
    return if organisation.nil? || email.nil?

    # Find or create an employee for the organisation
    employee = organisation.employees.find_or_create_by!(email: email.strip.downcase)
    # Sign 'em in
    sign_in_employee(employee, remember: true)

    # Track the login with Mixpanel
    track_log_in(employee)

    redirect_to resources_path
  end

  private

  def track_log_in(employee)
    MixpanelTracker.track_sign_in(employee, request.remote_ip)
  end
end
