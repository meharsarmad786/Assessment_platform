# Handle employees signing in (via magic link)
class Employees::SessionsController < ApplicationController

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

    # Get cracking!
    redirect_to landing_page_employee_assessments_path
  end

end
