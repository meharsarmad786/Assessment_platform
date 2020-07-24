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

    newly_invited_users = []
    emails = []

    ActiveRecord::Base.transaction do
      @locations.each do |location|
        next unless location.temp_representative_email.present?

        rep = User.find_or_initialize_by email: location.temp_representative_email
        rep.name = location.temp_representative_name

        if rep.persisted?
          # Save new name
          rep.save!

          # Assign to location
          location.update! representative: rep

          # Skip re-inviting, but still send an email.
          # If we have just invited them, re-use the token. Otherwise they
          # get an email with no token and have to just log in.
          existing_token = newly_invited_users.find{|u| u.id == rep.id}&.raw_invitation_token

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

    redirect_to root_path, notice: "Successfully launched assessment"

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, message: "Error creating reps for assessment #{@assessment.id}"
    flash.now[:alert] = "Oops, something went wrong. Please try again"

    # set up the extra variable we need for the show action
    @departments = @organisation.departments
    @show_representatives = @locations.any? &:has_temp_representative?
    render :show and return
  end

  def launch_employee_assessments
    @assessment.transition_to! :employee_assessment_launched
    redirect_to root_path
  end

  # Transitions the assessment to an `employee_assessment_closed` state
  def close_employee_assessments
    # Redirect the user if their employees have not responded.
    if @assessment.employee_assessments.none?
      flash[:alert] = "You cannot close the assessment. No employees have responded yet."
      redirect_to root_path
      return
    end

    begin
      ActiveRecord::Base.transaction do
        @assessment.transition_to! :employee_assessment_closed

        # Create a load of AggregatedAnswers
        query = <<~SQL.squish
          INSERT INTO aggregated_answers ( assessment_id, question_id, answer_value_chosen_option, gender, religion, count )
          SELECT
            submissions.assessment_id,
            questions.id as question_id,
            likert_values.chosen_option as answer_value_value,
            employee_assessments.gender,
            employee_assessments.religion,
            COUNT(*)
          FROM submissions
          JOIN employee_assessments ON submissions.result_id = employee_assessments.id
          JOIN answers ON submissions.id = answers.submission_id
          JOIN questions ON answers.question_id = questions.id
          JOIN likert_values ON answers.answer_value_id = likert_values.id
          WHERE submissions.assessment_id = #{@assessment.id}
          GROUP BY
            submissions.assessment_id,
            questions.id,
            likert_values.chosen_option,
            employee_assessments.gender,
            employee_assessments.religion
        SQL

        ActiveRecord::Base.connection.execute(query)

        redirect_to assessment_employee_results_path(@assessment)
      end
     rescue Exception => e
      Rollbar.error e, "Error closing assessment #{@assessment.id}"
      flash[:alert] = "Oops, something went wrong. Please try again."

      redirect_to root_path
     end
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
