# Handle employees signing in (via magic link) to finish their assessment
class Employees::SessionsController < ApplicationController
  include ::MagicLinks::Validation
  # Make sure we don't try and verify some kind of rep/admin with OTP;
  # we'll sign them out in a minute.
  skip_before_action :authenticate_with_otp!

  # Employees come to this via a magic link in an email. It signs them in
  # and gets them going on their assessment.
  #
  # For the time being magic links are re-usable. They should probably be
  # single use. There is a ticket to do that here:
  # https://www.pivotaltracker.com/story/show/180045874
  def new
    organisation, email = validate(params[:token])
    return if organisation.nil? || email.nil?

    # Find or create an employee for the organisation.
    #
    # Strip the email of whitespace when looking up, the same as Devise
    # does:
    # <https://github.com/heartcombo/devise/blob/8593801130f2df94a50863b5db535c272b00efe1/lib/devise/models/authenticatable.rb#L72>
    employee = organisation.employees.find_or_create_by!(email: email.strip.downcase)
    # Sign 'em in
    sign_in_employee employee

    # If the employee has an in-progress assessment, get them back to it
    assessment = employee.current_assessment
    unless assessment
      # If the employee has already submitted an assessment,
      if employee.has_submitted_for?(organisation.current_assessment)
        redirect_to root_url, alert: 'An assessment has already been submitted for that email address.'
      else
        # Get cracking!
        redirect_to landing_page_employee_assessments_path
      end
      return
    end

    # If the assessment is complete, but not submitted, they just need to enter
    # their demographic info
    if assessment.is_completed?
      redirect_to edit_employee_assessment_path(assessment)
      return
    end

    # What's the first incomplete section?
    section = assessment.first_incomplete_section
    # Fairly sure there must be one? Redirect them there.
    redirect_to employee_assessment_section_path(assessment, section.number)
  end
end
