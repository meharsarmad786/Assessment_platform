# Responsible for the concept of top level Assessments, which can be launched by
# organisations to collect assessment results from their respresentatives and
# employees, as self-assessments and employee assessments respectively.
class AssessmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment

  def edit
    # TODO: at some point, we might mark assessments as complete so that users
    # can set up another assessment.
    unless @assessment.in_state?(:setting_up)
      redirect_to root_path, alert: 'You already have an assessment in progress'
      return
    end
  end

  def update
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

          # Don't send the default Devise Invitable invitation email
          rep.skip_invitation = true
          # Pass in the current_user to store who invited the person.
          rep.invite!(current_user)
          location.update! representative: rep
        end
      end
    end

    @assessment.transition_to! :self_assessment_launched

    @organisation.representatives.distinct.each do |rep|
      # Skip sending an email to the person setting up the assessment
      next if rep == current_user

      # Re-invite the user here, so that we can get the token to put in the email.
      # It's kinda ugly, but I couldn't work out how to get the token here and
      # also not have to set the user's password when we create the user...
      rep.skip_invitation = true
      rep.invite!(current_user)

      rep.representative_for.each do |location|
        RepresentativeMailer.launch_self_assessment(rep, location.id).deliver_now
      end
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

  def find_organisation_and_assessment
    @organisation = current_user.owner_of
    @assessment = @organisation.assessments.find params[:id]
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
