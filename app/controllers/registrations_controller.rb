class RegistrationsController < Devise::RegistrationsController

  def new
    @no_of_employees = params[:no_of_employees]
    super
  end

  def create
    super
    # Don't show the user a flash message to say they're getting a confimation
    # email, since we take them to a special page to tell them that already.
    flash.delete(:notice)
  end

  # Interstital page we show to users after they've entered their email, but
  # before they've confirmed it.
  def awaiting_confirmation; end

  private
  def after_inactive_sign_up_path_for(resource)
    # Once the user has signed up, we send them a confirmation email they need
    # to click before they can get to the next step in the signup journey.
    # We redirect them to an interstitial page in the meantime.
    confirm_email_path
  end
end
