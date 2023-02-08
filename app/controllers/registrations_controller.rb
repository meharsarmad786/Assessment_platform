class RegistrationsController < Devise::RegistrationsController
  after_action :track_sign_up, only: :create

  def new
    respondents_string = params[:num_of_respondents]
    @num_of_schools = params[:num_of_schools].to_i
    @school_type = params[:school_type]
    @wants_student_surveys = ActiveModel::Type::Boolean.new.cast(params[:wants_student_surveys])
    students_on_role_string = params[:students_on_role]

    # These checks are to ensure that someone isn't messing with the query params
    if not_integer?(respondents_string)
      flash[:alert] = 'The number of staff must be a whole number.'
      redirect_to new_membership_path
      return
    end

    @num_of_respondents = respondents_string.to_i
    if @num_of_respondents < 1
      flash[:alert] = 'The number of staff must be 1 or greater.'
      redirect_to new_membership_path
      return
    end

    # Validate if a value is not a boolean
    if @wants_student_surveys.nil?
      flash[:alert] = 'Please select whether you wish to survey your Staff as well as Students or Staff only'
      redirect_to new_membership_path
      return
    end

    if @wants_student_surveys
      if not_integer?(students_on_role_string)
        flash[:alert] = 'The number of students must be a whole number.'
        redirect_to new_membership_path
        return
      end

      @students_on_role = students_on_role_string.to_i
      if @students_on_role < 1
        flash[:alert] = 'The number of students must be 1 or greater.'
        redirect_to new_membership_path
        return
      end
    end

    # Validate number of students if the Student Survey was selected
    if @wants_student_surveys && @students_on_role < 1
      flash[:alert] = 'Please enter a number greater than 0 for the number of Students'
      redirect_to new_membership_path
      return
    end

    super
  end

  # This method does a lot.
  # ... Do we have a controller/request spec for it?
  # - It creates a new user.
  # - Then it creates a new organisation for that user.
  # - Finally, it creates a new assessment for that org with the number of
  #   respondents from the params and the active surveys.
  def create
    @num_of_respondents = params[:num_of_respondents].to_i
    @num_of_schools = params[:num_of_schools].to_i
    @organisation_name = params[:organisation_name]
    @school_type = params[:school_type]
    wants_student_surveys = ActiveModel::Type::Boolean.new.cast(params[:wants_student_surveys])
    students_on_role = params[:students_on_role]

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
        permitted_domains: parsed_email.domain,
        membership_active_until: 1.year.from_now,
        school_type: @school_type
      }

      # Activate student surveys for an organisation
      organisation_params.merge!(student_surveys_enabled_at: Time.now) if wants_student_surveys

      if @school_type == 'multi_academy_trust'
        organisation_params.merge!(has_locations: true)
      end

      @organisation = resource.build_owner_of(organisation_params)
      @organisation.save!

      # Get the current active surveys for Staff and Reps.
      active_employee_survey = ActiveSurvey.find_by(respondent_type: :employee)
      active_representative_survey = ActiveSurvey.find_by(respondent_type: :representative)

      assessment_params = {
        num_of_respondents: @num_of_respondents,
        num_of_schools: @num_of_schools,
        employee_survey: active_employee_survey.survey,
        representative_survey: active_representative_survey.survey,
        students_on_role: students_on_role
      }

      # Set a Student Survey for an assessment if a school owner
      # declared they want to survey their students
      if wants_student_surveys
        active_student_survey = ActiveSurvey.find_by(respondent_type: :student)
        assessment_params.merge!(student_survey: active_student_survey.survey)
      end

      @assessment = @organisation.assessments.create!(assessment_params)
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

  # Checks to see if the String argument is not an integer
  def not_integer?(str)
    str.to_i.to_s != str
  end
end
