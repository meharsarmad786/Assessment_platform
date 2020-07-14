class RegistrationsController < Devise::RegistrationsController

  def new
    @num_of_respondents = params[:num_of_respondents].to_i
    if @num_of_respondents < 1
      redirect_to new_membership_path
      return
    end
    super
  end

  # This method does a lot.
  # - It creates a new user.
  # - Then it creates a new organisation for that user.
  # - Finally, if creates a new assessment for that org with the number of
  #   respondents from the params.
  def create
    num_of_respondents = params[:num_of_respondents].to_i
    new_user_email = params[:user][:email].downcase.strip

    ActiveRecord::Base.transaction do
      build_resource(sign_up_params)
      
      resource.save
      yield resource if block_given?
      if resource.persisted?
        if resource.active_for_authentication?
          sign_up(resource_name, resource)
          respond_with resource, location: after_sign_up_path_for(resource)
        else
          expire_data_after_sign_in!
          respond_with resource, location: after_inactive_sign_up_path_for(resource)
        end
      else
        clean_up_passwords resource
        set_minimum_password_length
        respond_with resource
        # TODO: Fix this so that the error message is displayed the form has
        # the num_of_respondents.
        # redirect_to new_user_registration_path(num_of_respondents: num_of_respondents)
        return
      end

      new_user = User.find_by(email: new_user_email)
      @organisation = new_user.build_owner_of
      @organisation.save!

      @assessment = @organisation.assessments.create!(num_of_respondents: num_of_respondents)
    end

    if @assessment.errors.any? || @organisation.errors.any?
      redirect_to new_user_registration_path(num_of_respondents: num_of_respondents)
      return
    end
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
