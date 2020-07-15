# Responsible for the concept of top level Assessments, which can be launched by
# organisations to collect assessment results from their respresentatives and
# employees, as self-assessments and employee assessments respectively.
class AssessmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_or_initialize_organisation
  before_action :find_assessment, only: [:show, :launch]

  def new
    current_assessment = current_user.owner_of.current_assessment

    # TODO: at some point, we might mark assessments as complete so that users
    # can set up another assessment.
    if current_assessment && !current_assessment.in_state?(:setting_up)
      redirect_to root_path, alert: 'You already have an assessment in progress'
      return
    end

    @assessment = current_user.owner_of.assessments.new
  end

  def create
    ActiveRecord::Base.transaction do
      @organisation.save!

      # Don't create a new assessment if there's already one started
      @assessment = @organisation.current_assessment || @organisation.assessments.new
      @assessment.save!

      if !@assessment.persisted? && !@organisation.persisted?
        raise ActiveRecord::Rollback
      end
    end

    if @assessment.errors.any? || @organisation.errors.any?
      render :new
      return
    end

    has_locations = params['locations'] == 'yes'
    has_departments = params['departments'] == 'yes'
    @organisation.update(
      has_locations: has_locations,
      has_departments: has_departments
    )

    # Remove unwanted locations and departments
    @organisation.locations.destroy_all unless has_locations
    @organisation.departments.destroy_all unless has_departments

    redirect_to after_create_path
  end

  # This `show` page corresponds to the final check page, before a user launches
  # their assessment.
  def show
    @locations = @organisation.locations
    @departments = @organisation.departments
    @show_representatives = @locations.any? &:has_temp_representative?
  end

  # Launch an assessment. If there are any representatives added, creates the users.
  def launch
    @locations = @organisation.locations

    if @locations.any? &:has_temp_representative?
      ActiveRecord::Base.transaction do
        @locations.each do |location|
          rep = User.find_or_initialize_by email: location.temp_representative_email
          rep.name = location.temp_representative_name

          unless rep.persisted?
            password = Devise.friendly_token
            rep.reset_password password, password
          end

          # Don't send Devise's default confirmation email
          rep.skip_confirmation_notification!
          # TODO: don't confirm the user now, do it as part of them clicking the
          # link in the email we send, once we send them a link.
          rep.update(confirmed_at: Time.now)
          rep.save!
          location.update! representative: rep
        end
      end
    end

    @assessment.transition_to! :self_assessment_launched

    @locations.each do |location|
      # Skip sending an email to the person setting up the assessment; they are
      # already confirmed
      next if location.representative.nil? || location.representative == current_user
      RepresentativeMailer.launch_self_assessment(location.id).deliver_now
    end

    redirect_to root_path, notice: "Successfully launched assessment"

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, message: "Error creating reps for assessment #{@assessment.id}"
    flash.now[:alert] = "Oops, something went wrong. Please try again"

    # set up the extra variable we need for the show action
    @show_representatives = @locations.any? &:has_temp_representative?
    render :show and return
  end

  private

  def find_assessment
    @assessment = current_user.owner_of.assessments.find params[:id]
  end

  def find_or_initialize_organisation
    @organisation = current_user.owner_of || current_user.build_owner_of
  end

  def after_create_path
    if @assessment.organisation.has_locations
      new_location_path
    elsif @assessment.organisation.has_departments
      new_department_path
    else
      assessment_path(@assessment)
    end
  end
end
