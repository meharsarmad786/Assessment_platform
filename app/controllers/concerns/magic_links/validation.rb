# Module to contain common validation of MagicLinks found in the Employee
# Assessment login and Employee Library login.
module MagicLinks::Validation
  extend ActiveSupport::Concern

  def validate(param_token)
    # These have an email & organisation ID.
    token = MagicLink.validate param_token
    unless token
      redirect_to root_url, alert: "Whoops! That link wasn't valid or has expired, please try again."
      return
    end

    organisation = Organisation.find token['organisation_id']
    email = token['email']
    return organisation, email
  end
end
