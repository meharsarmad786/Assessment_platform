# Handle employees signing in (via magic link)
class Employees::SessionsController < ApplicationController
  # Make sure we don't try and verify some kind of rep/admin with OTP; 
  # we'll sign them out in a minute.
  skip_before_action :authenticate_with_otp!

  # Employees come to this via a magic link in an email. It signs them in
  # and gets them going on their assessment.
  #
  # For the time being magic links are re-usable, see discussion in
  # https://www.pivotaltracker.com/story/show/173643224.
  def new
    # These have an email & organisation ID.
    token = MagicLink.validate params[:token]

    unless token
      # We can't tell what organisation this was for right now; I'll come back
      # to this...we'll need to pop the organisation ID in the URL elsewhere
      redirect_to root_url, alert: "Whoops! That link wasn't valid or has expired, please try again."
      return
    end

    organisation = Organisation.find token['organisation_id']
    email = token['email']

    # Find or create an employee for the organisation
    employee = organisation.employees.find_or_create_by!(email: email)

    # Sign 'em in
    sign_in_employee employee

    # If the employee has an in-progress assessment, get them back to it
    assessment = employee.current_assessment
    unless assessment
      # If the employee has already submitted an assessment,
      already_sumbitted = employee.employee_assessments.includes(:submission)
        .where(submissions: { assessment: organisation.current_assessment })
        .count > 0
      if already_sumbitted
        redirect_to root_url, alert: "An assessment has already been submitted for that email address."
        return
      else
        # Get cracking!
        redirect_to landing_page_employee_assessments_path
        return
      end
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
