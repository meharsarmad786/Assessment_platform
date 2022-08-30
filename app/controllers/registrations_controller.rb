class RegistrationsController < Devise::RegistrationsController
  after_action :track_sign_up, only: :create

  def new
    @num_of_respondents = params[:num_of_respondents].to_i
    @num_of_schools = params[:num_of_schools].to_i
    @organisation_type = params[:organisation_type]
    @school_type = params[:school_type]

    # In case someone tries to sign up by visiting '/users/sign_up', take them
    # back to the start. They have to choose what type of organisation they want
    # to sign up for!
    redirect_to root_path and return unless @organisation_type.present?

    if @num_of_respondents < 1
      # This check is to ensure that someone isn't messing with the query params
      flash[:alert] = 'Please enter a number greater than 0 for the number of Employees'
      redirect_to new_membership_path
      return
    end
    super
  end

  # This method does a lot.
  # - It creates a new user.
  # - Then it creates a new organisation for that user.
  # - Finally, it creates a new assessment for that org with the number of
  #   respondents from the params and the active surveys.
  def create
    @num_of_respondents = params[:num_of_respondents].to_i
    @num_of_schools = params[:num_of_schools].to_i
    @organisation_type = params[:organisation_type]
    @organisation_name = params[:organisation_name]
    @school_type = params[:school_type]

    ActiveRecord::Base.transaction do
      # A lot of the code below has been lifted out of Devise.
      # `resource` in this method is a new User.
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
        render :new
        return
      end

      # Parse the user's email address to add it to the permitted domains for the
      # organisation.
      parsed_email = Mail::Address.new(resource.email)

      organisation_params = {
        name: params[:organisation_name],
        organisation_type: params[:organisation_type],
        permitted_domains: parsed_email.domain,
        membership_active_until: 1.year.from_now,
        school_type: @school_type
      }

      if @school_type == 'multi_academy_trust'
        organisation_params.merge!(has_locations: true)
      end

      @organisation = resource.build_owner_of(organisation_params)

      @organisation.save!

      # Get the current two active surveys.
      active_employee_survey = ActiveSurvey.find_by(respondent_type: :employee, organisation_type: @organisation.organisation_type)
      active_representative_survey = ActiveSurvey.find_by(respondent_type: :representative, organisation_type: @organisation.organisation_type)

      @assessment = @organisation.assessments.create!(
        num_of_respondents: @num_of_respondents,
        num_of_schools: @num_of_schools,
        employee_survey: active_employee_survey.survey,
        representative_survey: active_representative_survey.survey
      )
    end

    # TODO: I don't think you can get here because the create! and save!
    # above will raise exceptions... but I'm not here to fix this.
    if @assessment.errors.any? || @organisation.errors.any?
      redirect_to new_user_registration_path(num_of_respondents: @num_of_respondents, school_type: @school_type)
    end
  end

  # Interstital page we show to users after they've entered their email, but
  # before they've confirmed it.
  def awaiting_confirmation; end

  private

  def after_inactive_sign_up_path_for(_resource)
    # Once the user has signed up, we send them a confirmation email they need
    # to click before they can get to the next step in the signup journey.
    # We redirect them to an interstitial page in the meantime.
    confirm_email_path
  end

  # Set up mixpanel tracker for user sign up
  def track_sign_up
    if resource.persisted?
      MixpanelTracker.track_sign_up(resource, request.remote_ip)
    end
  end
end
