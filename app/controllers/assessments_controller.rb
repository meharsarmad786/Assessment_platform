# Responsible for the concept of top level Assessments, which can be launched by
# organisations to collect assessment results from their respresentatives and
# employees, as self-assessments and employee assessments respectively.
class AssessmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment
  before_action :ensure_assessment_is_paid!

  def edit
    # TODO: at some point, we might mark assessments as complete so that users
    # can set up another assessment.
    unless @assessment.in_state?(:setting_up)
      redirect_to root_path, alert: 'You already have an assessment in progress'
    end
  end

  # This doesn't actually update the assessment at all anymore, only the
  # organisation.
  # TODO: refactor this into the organisation controller!
  def update
    if @organisation.update(organisation_params)
      # Remove unwanted locations and departments
      @assessment.locations.destroy_all unless @organisation.has_locations
      @assessment.departments.destroy_all unless @organisation.has_departments

      redirect_to after_update_path
    else
      flash.now[:alert] = 'Something went wrong, please try again'
      render :edit
    end
  end

  # This `show` page corresponds to the final check page, before a user launches
  # their assessment.
  def show
    @locations = @assessment.locations
    @departments = @assessment.departments
    @show_representatives = @locations.any?(&:has_temp_representative?)

    if @organisation.school_type == 'multi_academy_trust'
      render 'multi_academy_trust_show'
    else
      render 'show'
    end
  end

  # Launch an assessment. If there are any representatives added, creates the users.
  def launch
    @locations = @assessment.locations

    newly_invited_users = []
    emails = []

    ActiveRecord::Base.transaction do
      @locations.each do |location|
        next unless location.temp_representative_email.present?

        rep = User.find_or_initialize_by email: location.temp_representative_email.downcase
        rep.name = location.temp_representative_name

        if rep.persisted?
          # Save new name
          rep.save!

          # Assign to location
          location.update! representative: rep

          # Skip re-inviting, but still send an email.
          # If we have just invited them, re-use the token. Otherwise they
          # get an email with no token and have to just log in.
          existing_token = newly_invited_users.find { |u| u.id == rep.id }&.raw_invitation_token

          # Send an email, unless it's the current user
          unless rep == current_user
            emails.push(RepresentativeMailer.launch_self_assessment(rep.id, location.id, token: existing_token))
          end
        else

          # Don't send the default Devise Invitable invitation email
          rep.skip_invitation = true
          # Pass in the current_user to store who invited the person.
          rep.invite!(current_user)

          # Save new name
          rep.save!

          # Assign to location
          location.update! representative: rep

          # And invite them
          emails.push(RepresentativeMailer.launch_self_assessment(rep.id, location.id, token: rep.raw_invitation_token))

          # Store this instance so we can re-use the token if they're being
          # invited more than once in one sitting
          newly_invited_users.push(rep)
        end
      end

      @assessment.transition_to! :self_assessment_launched
    end

    # Now we're out of that transaction, send the emails
    emails.each(&:deliver_now)

    redirect_to root_path, notice: 'Successfully created account'
  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, message: "Error creating reps for assessment #{@assessment.id}"
    flash.alert = e.message

    redirect_to assessment_path(@assessment)
  end

  def launch_staff_surveys
    @assessment.transition_to! :employee_assessment_launched
    redirect_to root_path
  end

  def launch_student_surveys
    if @assessment.launch_student_survey!
      redirect_to root_path
    else
      redirect_to root_path, alert: @assessment.errors.full_messages.first
    end
  end

  # Transitions the assessment to an `employee_assessment_closed` state
  def close_staff_surveys
    # Redirect the user if their employees have not responded.
    if @assessment.staff_surveys.none?
      flash[:alert] = 'You cannot close the assessment. No employees have responded yet.'
      redirect_to root_path
      return
    end

    ActiveRecord::Base.transaction do
      @assessment.transition_to! :employee_assessment_closed

      ProcessAssessmentWorker.perform_async(@assessment.id)
    end
    redirect_to root_path
  rescue => e
    Rollbar.error e, "Error closing assessment #{@assessment.id}"
    flash[:alert] = 'Oops, something went wrong. Please try again.'

    redirect_to root_path
  end

  def close_student_surveys
    # Redirect the user if their students have not responded.
    if @assessment.student_surveys.submitted.none?
      flash[:alert] = 'You cannot close the assessment. No students have responded yet.'
      redirect_to root_path
      return
    end
    @assessment.close_student_survey!
    ProcessStudentSurveyWorker.perform_async(@assessment.id)
    redirect_to root_path
  rescue => e
    Rollbar.error e, "Error closing assessment #{@assessment.id}"
    flash[:alert] = 'Oops, something went wrong. Please try again.'

    redirect_to root_path
  end

  # Page for users to download Assessment Mark assets
  def mark_information; end

  # After the payment step an owner will start editing the assessment
  def start
    redirect_to edit_assessment_path(@assessment)
  end

  private

  def organisation_params
    params.require(:organisation).permit(:has_locations, :has_departments)
  end

  def find_organisation_and_assessment
    @organisation = current_user.owner_of
    @assessment = @organisation.assessments.find params[:id]
  end

  def after_update_path
    if @organisation.has_locations
      new_location_path
    elsif @organisation.has_departments
      new_department_path
    else
      assessment_path(@assessment)
    end
  end
end
